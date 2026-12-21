
import { McpServer } from "@modelcontextprotocol/server";
import { createMcpHandler } from "agents/mcp/server";
import { z } from "zod";

type Metric = {
  metric: string;
  value: number;          // normalized to [-1, 1]
  confidence: number;     // [0, 1]
  source?: string;
  asOf?: string;
  note?: string;
};

type PathSpec = {
  label: string;
  weights: Record<string, number>;
};

const PATHS: Record<string, PathSpec> = {
  shipowner_operations: {
    label: "大型船东：航运/航次运营",
    weights: {
      seaborne_trade_growth: 0.11,
      ton_mile_growth: 0.13,
      freight_rate_momentum: 0.11,
      fleet_growth_inverse: 0.10,
      orderbook_risk_inverse: 0.09,
      port_throughput_growth: 0.06,
      digitalization_intensity: 0.08,
      green_transition_intensity: 0.05,
      job_postings_growth: 0.08,
      salary_growth: 0.05,
      user_skill_match: 0.14
    }
  },
  shipyard_business_project: {
    label: "大型船厂：船舶经营/项目管理",
    weights: {
      newbuilding_orders_growth: 0.17,
      shipyard_orderbook_years: 0.14,
      newbuilding_price_momentum: 0.09,
      yard_capacity_tightness: 0.09,
      fleet_age_pressure: 0.08,
      green_transition_intensity: 0.07,
      shipowner_profitability: 0.07,
      job_postings_growth: 0.08,
      salary_growth: 0.06,
      user_skill_match: 0.15
    }
  },
  port_operations: {
    label: "大型港口：船舶计划/生产运营",
    weights: {
      port_throughput_growth: 0.17,
      container_throughput_growth: 0.14,
      foreign_trade_growth: 0.09,
      industrial_output_growth: 0.07,
      digitalization_intensity: 0.08,
      automation_displacement_inverse: 0.08,
      job_postings_growth: 0.09,
      salary_growth: 0.06,
      platform_stability: 0.08,
      user_skill_match: 0.14
    }
  }
};

const METRIC_GUIDE = [
  ["seaborne_trade_growth", "全球海运贸易增速信号"],
  ["ton_mile_growth", "吨海里需求增速信号"],
  ["freight_rate_momentum", "运价/租金趋势"],
  ["fleet_growth_inverse", "船队增速的反向风险信号；供给越慢越高"],
  ["orderbook_risk_inverse", "Orderbook/Fleet 的反向风险信号；订单越低越高"],
  ["port_throughput_growth", "港口货物吞吐增速"],
  ["container_throughput_growth", "集装箱吞吐增速"],
  ["foreign_trade_growth", "外贸增长"],
  ["industrial_output_growth", "工业生产增长"],
  ["digitalization_intensity", "数字化升级强度"],
  ["green_transition_intensity", "绿色船舶/减碳改造强度"],
  ["newbuilding_orders_growth", "新船订单增速"],
  ["shipyard_orderbook_years", "船厂手持订单覆盖年限"],
  ["newbuilding_price_momentum", "新造船价格趋势"],
  ["yard_capacity_tightness", "船厂产能紧张程度"],
  ["fleet_age_pressure", "老龄船替换压力"],
  ["shipowner_profitability", "船东盈利情况"],
  ["automation_displacement_inverse", "自动化替代风险的反向信号；越不易替代越高"],
  ["job_postings_growth", "目标岗位招聘量趋势"],
  ["salary_growth", "薪资趋势"],
  ["platform_stability", "大型平台稳定性"],
  ["user_skill_match", "个人技能匹配度"]
];

function clip(v: number, lo=-1, hi=1) {
  return Math.max(lo, Math.min(hi, v));
}

function scorePaths(metrics: Metric[]) {
  const byName = new Map(metrics.map(m => [m.metric, m]));
  return Object.entries(PATHS).map(([path, spec]) => {
    let present = 0;
    let weighted = 0;
    let confWeighted = 0;
    const total = Object.values(spec.weights).reduce((a,b) => a+b, 0);
    const missing: string[] = [];
    const contributors: any[] = [];

    for (const [name, weight] of Object.entries(spec.weights)) {
      const m = byName.get(name);
      if (!m) {
        missing.push(name);
        continue;
      }
      const value = clip(m.value);
      const conf = clip(m.confidence, 0, 1);
      present += weight;
      weighted += weight * value;
      confWeighted += weight * conf;
      contributors.push({
        metric: name,
        value,
        weight,
        impact: Number((weight * value).toFixed(4)),
        confidence: conf,
        source: m.source ?? "unspecified",
        asOf: m.asOf ?? null
      });
    }
    const coverage = total ? present / total : 0;
    const normalized = present ? weighted / present : 0;
    const score = (normalized + 1) * 50;  // [-1,1] -> [0,100]
    const dataConfidence = present ? confWeighted / present : 0;
    const confidence = dataConfidence * coverage;

    contributors.sort((a,b) => Math.abs(b.impact) - Math.abs(a.impact));

    return {
      path,
      label: spec.label,
      score: Number(score.toFixed(1)),
      coverage: Number(coverage.toFixed(3)),
      confidence: Number(confidence.toFixed(3)),
      missingMetrics: missing,
      topContributors: contributors.slice(0, 6)
    };
  }).sort((a,b) => b.score - a.score);
}

async function worldBankLatest(country: string, indicator: string) {
  const url = new URL(`https://api.worldbank.org/v2/country/${encodeURIComponent(country)}/indicator/${encodeURIComponent(indicator)}`);
  url.searchParams.set("format", "json");
  url.searchParams.set("per_page", "20");

  const r = await fetch(url.toString(), {
    headers: {"User-Agent": "shipping-career-mcp-free-v1/1.0"}
  });
  if (!r.ok) throw new Error(`World Bank API ${r.status}`);
  const payload: any = await r.json();
  const rows = Array.isArray(payload) && payload.length > 1 ? payload[1] : [];
  for (const row of rows ?? []) {
    if (row?.value !== null && row?.value !== undefined) {
      return {
        country: row?.country?.value ?? country,
        indicator,
        date: row?.date,
        value: row?.value,
        source: "World Bank Indicators API",
        url: url.toString()
      };
    }
  }
  throw new Error("No non-null World Bank observation found");
}

async function worldBankHistory(country: string, indicator: string, years: number) {
  const url = new URL(`https://api.worldbank.org/v2/country/${encodeURIComponent(country)}/indicator/${encodeURIComponent(indicator)}`);
  url.searchParams.set("format", "json");
  url.searchParams.set("per_page", "100");
  const r = await fetch(url.toString(), {
    headers: {"User-Agent": "shipping-career-mcp-free-v1/1.0"}
  });
  if (!r.ok) throw new Error(`World Bank API ${r.status}`);
  const payload: any = await r.json();
  const rows = (Array.isArray(payload) && payload.length > 1 ? payload[1] : [])
    .filter((x:any) => x?.value !== null && x?.value !== undefined)
    .slice(0, years)
    .map((x:any) => ({date: x.date, value: x.value}));
  return {country, indicator, observations: rows, source: "World Bank Indicators API"};
}
async function getMotPortSnapshot() {
  // Free V1.1:
  // 先使用交通运输部最新已核实的“交通运输经济运行情况”页面。
  // 后续再升级为自动发现最新月份。
  const url =
    "https://xxgk.mot.gov.cn/jigou/zhghs/202607/t20260721_4210106.html";

  const r = await fetch(url, {
    headers: {
      "User-Agent": "shipping-career-mcp-free-v1/1.1"
    }
  });

  if (!r.ok) {
    throw new Error(`MOT request failed: ${r.status}`);
  }

  const html = await r.text();
  // 去掉 HTML 标签，便于正则提取正文
  const text = html
    .replace(/<script[\s\S]*?<\/script>/gi, " ")
    .replace(/<style[\s\S]*?<\/style>/gi, " ")
    .replace(/<[^>]+>/g, " ")
    .replace(/&nbsp;|&#160;/g, " ")
    .replace(/\s+/g, " ");

 const portMatch = text.match(
    /(?:全国港口)?(?:完成)?(?:港口)?货物吞吐量\s*([0-9.]+)\s*亿吨[^。]{0,100}?同比(?:增长|下降)\s*([0-9.]+)%/
  );

   const containerMatch = text.match(
    /(?:完成)?(?:港口)?集装箱吞吐量\s*([0-9.]+)\s*亿标箱[^。]{0,100}?同比(?:增长|下降)\s*([0-9.]+)%/
  );
  const foreignTradeMatch = text.match(
    /外贸吞吐量同比(?:增长|下降)\s*([0-9.]+)%/
  );

  if (!portMatch || !containerMatch) {
    throw new Error("Unable to parse MOT port statistics");
  }

  return {
    period: "2026年上半年",
    port_cargo_throughput_100m_tons: Number(portMatch[1]),
    port_cargo_growth_pct: Number(portMatch[2]),
    container_throughput_100m_teu: Number(containerMatch[1]),
    container_growth_pct: Number(containerMatch[2]),
    foreign_trade_growth_pct: foreignTradeMatch
      ? Number(foreignTradeMatch[1])
      : null,
    source: "中华人民共和国交通运输部 综合规划司",
    source_url: url
  };
}
async function getChinaShipbuildingSnapshot() {
  const url =
    "https://www.ln.gov.cn/web/ywdt/rdgz/2026072506530941964/index.shtml";

  const r = await fetch(url, {
    headers: {
      "User-Agent": "shipping-career-mcp-free-v1/1.1"
    }
  });

  if (!r.ok) {
    throw new Error(`Shipbuilding data request failed: ${r.status}`);
  }

  const html = await r.text();

  const text = html
    .replace(/<script[\s\S]*?<\/script>/gi, " ")
    .replace(/<style[\s\S]*?<\/style>/gi, " ")
    .replace(/<[^>]+>/g, " ")
    .replace(/&nbsp;|&#160;/g, " ")
    .replace(/\s+/g, " ");

  const completionMatch = text.match(
    /造船完工量(?:为)?\s*([0-9.]+)\s*万载重吨[^。]{0,100}?同比(增长|下降)\s*([0-9.]+)%/
  );

  const newOrdersMatch = text.match(
    /新接订单量(?:达到|为)?\s*([0-9.]+)\s*万载重吨[^。]{0,100}?同比(增长|下降)\s*([0-9.]+)%/
  );

  const orderbookMatch = text.match(
    /手持订单量(?:达到|为)?\s*([0-9.]+)\s*万载重吨[^。]{0,100}?同比(增长|下降)\s*([0-9.]+)%/
  );

  const greenMatch = text.match(
    /新接绿色船舶订单占国际市场份额超过\s*([0-9.]+)%/
  );

  if (!completionMatch || !newOrdersMatch || !orderbookMatch) {
    throw new Error("Unable to parse China shipbuilding statistics");
  }

  const signedGrowth = (direction: string, value: string) =>
    direction === "下降" ? -Number(value) : Number(value);

  return {
    period: "2026年上半年",

    shipbuilding_completion_10k_dwt: Number(completionMatch[1]),
    shipbuilding_completion_growth_pct: signedGrowth(
      completionMatch[2],
      completionMatch[3]
    ),

    new_orders_10k_dwt: Number(newOrdersMatch[1]),
    new_orders_growth_pct: signedGrowth(
      newOrdersMatch[2],
      newOrdersMatch[3]
    ),

    orderbook_10k_dwt: Number(orderbookMatch[1]),
    orderbook_growth_pct: signedGrowth(
      orderbookMatch[2],
      orderbookMatch[3]
    ),

    green_new_order_global_share_pct: greenMatch
      ? Number(greenMatch[1])
      : null,

    source: "工业和信息化部船舶工业统计数据 / 中国政府网转载",
    source_url: url
  };
}
async function getCdfiSnapshot() {
  const url =
    "https://www.sse.net.cn/index/singleIndex?indexType=cdfi";

  const r = await fetch(url, {
    headers: {
      "User-Agent": "shipping-career-mcp-free-v1/1.1"
    }
  });

  if (!r.ok) {
    throw new Error(`CDFI request failed: ${r.status}`);
  }

  const html = await r.text();

  const text = html
    .replace(/<script[\s\S]*?<\/script>/gi, " ")
    .replace(/<style[\s\S]*?<\/style>/gi, " ")
    .replace(/<[^>]+>/g, " ")
    .replace(/&nbsp;|&#160;/g, " ")
    .replace(/\s+/g, " ");

  const dateMatch = text.match(
    /(20\d{2}-\d{2}-\d{2})\s*与上期比涨跌/
  );

  function extractIndex(name: string) {
    const escaped = name.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

    const match = text.match(
      new RegExp(
        escaped +
          "[^0-9]{0,80}([0-9]+(?:\\.[0-9]+)?)\\s*([+-]?[0-9]+(?:\\.[0-9]+)?)"
      )
    );

    if (!match) {
      return null;
    }

    return {
      index: Number(match[1]),
      change_from_previous: Number(match[2])
    };
  }

  const composite = extractIndex("综合指数");
  const ironOre = extractIndex("铁矿石运价指数");
  const coal = extractIndex("煤炭运价指数");
  const grain = extractIndex("粮食(大豆)运价指数");
  const nickel = extractIndex("镍矿运价指数");

  if (!composite) {
    throw new Error("Unable to parse CDFI composite index");
  }

  return {
    date: dateMatch ? dateMatch[1] : null,

    composite_index: composite.index,
    composite_change: composite.change_from_previous,

    iron_ore_index: ironOre?.index ?? null,
    iron_ore_change: ironOre?.change_from_previous ?? null,

    coal_index: coal?.index ?? null,
    coal_change: coal?.change_from_previous ?? null,

    grain_index: grain?.index ?? null,
    grain_change: grain?.change_from_previous ?? null,

    nickel_index: nickel?.index ?? null,
    nickel_change: nickel?.change_from_previous ?? null,

    source: "上海航运交易所 CDFI",
    source_url: url
  };
}
function createServer(env: any) {
  const server = new McpServer({
    name: "Shipping Career Decision MCP — Free V1",
    version: "1.0.0"
  });

  server.registerTool(
    "get_metric_guide",
    {
      description: "返回三大职业方向评分所需指标清单和含义。用于知道下一步该收集哪些实时/最新数据。",
      inputSchema: {}
    },
    async () => ({
      content: [
        {
          type: "text",
          text: JSON.stringify(
            {
              normalization:
                "所有职业评分输入信号统一归一化到[-1,1]：-1明显不利，0中性，+1明显有利；confidence为[0,1]。",
              metrics: METRIC_GUIDE
            },
            null,
            2
          )
        }
      ]
    })
  );

  server.registerTool(
    "get_world_bank_indicator",
    {
      description: "免费读取 World Bank Indicators API 最新公开宏观指标。",
      inputSchema: {
        country: z.string().describe("国家代码，如 CHN、USA、WLD"),
        indicator: z.string().describe("World Bank indicator code，如 NY.GDP.MKTP.KD.ZG")
      }
    },
    async ({country, indicator}) => {
      const data = await worldBankLatest(country, indicator);
      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(data, null, 2)
          }
        ]
      };
    }
  );

  server.registerTool(
    "get_world_bank_history",
    {
      description: "免费读取 World Bank Indicators API 的历史序列，用于周期比较。",
      inputSchema: {
        country: z.string().describe("国家代码，如 CHN、USA、WLD"),
        indicator: z.string().describe("World Bank indicator code"),
        years: z.number().int().min(3).max(30).default(15)
      }
    },
    async ({country, indicator, years}) => {
      const data = await worldBankHistory(country, indicator, years);
      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(data, null, 2)
          }
        ]
      };
    }
  );

  server.registerTool(
    "get_free_macro_snapshot",
    {
      description: "免费抓取一组中国/全球宏观公开指标，作为航运职业周期分析的宏观底座。",
      inputSchema: {}
    },
    async () => {
      const queries = [
        ["CHN", "NY.GDP.MKTP.KD.ZG", "中国GDP实际增速"],
        ["CHN", "NV.IND.TOTL.KD.ZG", "中国工业增加值增速"],
        ["CHN", "NE.TRD.GNFS.ZS", "中国贸易占GDP比重"],
        ["WLD", "NY.GDP.MKTP.KD.ZG", "全球GDP实际增速"],
        ["WLD", "NE.TRD.GNFS.ZS", "全球贸易占GDP比重"]
      ] as const;

     const rows = await Promise.all(
  queries.map(async ([country, indicator, label]) => {
    try {
      return {
        label,
        ...(await worldBankLatest(country, indicator))
      };
    } catch (e:any) {
      return {
        label,
        country,
        indicator,
        error: String(e?.message ?? e)
      };
    }
  })
);      return {content: [{type: "text", text: JSON.stringify({
        note: "这些数据是免费宏观底座，并非高频航运指标。最新航运/造船/港口信号仍应由官方月度/季度数据或后续免费接口补充。",
        rows
      }, null, 2)}]};
    }
  );
  server.registerTool(
    "get_china_port_snapshot",
    {
      description: "读取交通运输部最新已接入的中国港口货物、集装箱和外贸吞吐数据。",
      inputSchema: {}
    },
    async () => {
      const data = await getMotPortSnapshot();

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(data, null, 2)
          }
        ]
      };
    }
  );

  server.registerTool(
    "score_three_career_paths",
    {
      description: "根据最新信号对三个职业方向评分；缺失指标不会当0，而会降低coverage/confidence。",
      inputSchema: {
        metrics: z.array(z.object({
          metric: z.string(),
          value: z.number().min(-1).max(1),
          confidence: z.number().min(0).max(1).default(0.7),
          source: z.string().optional(),
          asOf: z.string().optional(),
          note: z.string().optional()
        })).min(1)
      }
    },
    async ({metrics}) => ({
      content: [{
        type: "text",
        text: JSON.stringify({
          methodology: "加权评分；score 0-100。coverage=该方向已有指标权重占比；confidence=数据置信度×覆盖率。结果是决策辅助，不是统计预测概率。",
          ranking: scorePaths(metrics as Metric[])
        }, null, 2)
      }]
    })
  );
  server.registerTool(
    "get_china_shipbuilding_snapshot",
    {
      description: "读取中国最新已接入的造船完工量、新接订单、手持订单和绿色船舶订单数据。",
      inputSchema: {}
    },
    async () => {
      const data = await getChinaShipbuildingSnapshot();

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(data, null, 2)
          }
        ]
      };
    }
  );
  server.registerTool(
    "get_cdfi_snapshot",
    {
      description: "读取上海航运交易所最新中国进口干散货运价指数 CDFI 及主要分项。",
      inputSchema: {}
    },
        async () => {
      const data = await getCdfiSnapshot();

      if (data.date) {
        const rows = [
          ["CDFI_composite", data.composite_index],
          ["CDFI_composite_change", data.composite_change],
          ["CDFI_iron_ore", data.iron_ore_index],
          ["CDFI_iron_ore_change", data.iron_ore_change],
          ["CDFI_coal", data.coal_index],
          ["CDFI_coal_change", data.coal_change],
          ["CDFI_grain", data.grain_index],
          ["CDFI_grain_change", data.grain_change],
          ["CDFI_nickel", data.nickel_index],
          ["CDFI_nickel_change", data.nickel_change]
        ];

        for (const [metric, value] of rows) {
          if (value === null) continue;

          await env.shipping_career_history
            .prepare(`
              INSERT INTO market_history (metric, value, date, source)
              VALUES (?, ?, ?, ?)
              ON CONFLICT(metric, date)
              DO UPDATE SET
                value = excluded.value,
                source = excluded.source,
                created_at = CURRENT_TIMESTAMP
            `)
            .bind(metric, value, data.date, data.source)
            .run();
        }
      }

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(data, null, 2)
          }
        ]
      };
    }
  );

  server.registerTool(
      "demo_score",
    {
      description: "用一组示例信号演示三个方向的评分输出。示例值不是实时事实，只用于测试MCP是否工作。",
      inputSchema: {}
    },
    async () => {
      const demo: Metric[] = [
        {metric:"seaborne_trade_growth", value:0.15, confidence:0.6, source:"DEMO"},
        {metric:"ton_mile_growth", value:0.25, confidence:0.6, source:"DEMO"},
        {metric:"freight_rate_momentum", value:0.20, confidence:0.5, source:"DEMO"},
        {metric:"fleet_growth_inverse", value:-0.10, confidence:0.6, source:"DEMO"},
        {metric:"orderbook_risk_inverse", value:-0.20, confidence:0.6, source:"DEMO"},
        {metric:"newbuilding_orders_growth", value:0.85, confidence:0.8, source:"DEMO"},
        {metric:"shipyard_orderbook_years", value:0.80, confidence:0.8, source:"DEMO"},
        {metric:"newbuilding_price_momentum", value:0.55, confidence:0.7, source:"DEMO"},
        {metric:"yard_capacity_tightness", value:0.70, confidence:0.7, source:"DEMO"},
        {metric:"port_throughput_growth", value:0.35, confidence:0.8, source:"DEMO"},
        {metric:"container_throughput_growth", value:0.55, confidence:0.8, source:"DEMO"},
        {metric:"foreign_trade_growth", value:0.35, confidence:0.7, source:"DEMO"},
        {metric:"industrial_output_growth", value:0.25, confidence:0.7, source:"DEMO"},
        {metric:"digitalization_intensity", value:0.55, confidence:0.6, source:"DEMO"},
        {metric:"green_transition_intensity", value:0.60, confidence:0.7, source:"DEMO"},
        {metric:"automation_displacement_inverse", value:0.25, confidence:0.5, source:"DEMO"},
        {metric:"platform_stability", value:0.75, confidence:0.7, source:"DEMO"},
        {metric:"job_postings_growth", value:0.30, confidence:0.5, source:"DEMO"},
        {metric:"salary_growth", value:0.25, confidence:0.5, source:"DEMO"},
        {metric:"user_skill_match", value:0.70, confidence:0.8, source:"DEMO"}
      ];
      return {content: [{type: "text", text: JSON.stringify({
        warning: "DEMO only — values are not real-time facts.",
        ranking: scorePaths(demo)
      }, null, 2)}]};
    }
  );
  server.registerTool(
    "get_metric_history",
    {
      description: "从 D1 数据库读取指定市场指标的历史记录。",
      inputSchema: {
        metric: z.string().describe("指标名，例如 CDFI_composite、CDFI_coal、CDFI_iron_ore"),
        limit: z.number().int().min(1).max(365).default(30)
      }
    },
    async ({metric, limit}) => {
      const result = await env.shipping_career_history
        .prepare(`
          SELECT metric, value, date, source, created_at
          FROM market_history
          WHERE metric = ?
          ORDER BY date DESC
          LIMIT ?
        `)
        .bind(metric, limit)
        .all();

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(result.results, null, 2)
          }
        ]
      };
    }
  );
  server.registerTool(
    "debug_cdfi_history_page",
    {
      description:
        "临时测试 Cloudflare Worker 是否能访问上海航交所 CDFI 多期查询页面，并提取历史查询接口变量与 SelLine 参数。",
      inputSchema: {}
    },
    async () => {
      try {
        const url = "https://www1.sse.net.cn/index/cdfiAdvanceNew.jsp";

        const r = await fetch(url, {
          redirect: "follow",
          headers: {
            "User-Agent": "shipping-career-mcp-free-v1/1.1"
          }
        });

        if (!r.ok) {
          throw new Error(`CDFI history page request failed: ${r.status}`);
        }

        const html = await r.text();

        const formActions = Array.from(
          html.matchAll(/<form[^>]*action=["']?([^"' >]+)/gi)
        )
          .slice(0, 10)
          .map((m) => m[1]);

        const inputNames = Array.from(
          html.matchAll(/<input[^>]*name=["']([^"']+)["']/gi)
        )
          .slice(0, 50)
          .map((m) => m[1]);

        const scriptSources = Array.from(
          html.matchAll(/<script[^>]*src=["']([^"']+)["']/gi)
        ).map((m) => m[1]);

        const queryCdfiSnippets =
          html.match(
            /.{0,500}(function\s+queryCDFI|queryCDFI\s*=|queryCDFI\(|CDFIListOutput|getJdateByType).{0,1200}/gi
          )?.slice(0, 20) ?? [];

        const indexListSource =
          scriptSources.find((src) => /indexList\.js/i.test(src)) ??
          "../resource/js/index/indexList.js";

        const jsUrl = new URL(indexListSource, r.url).toString();

        let jsStatus: number | null = null;
        let jsText = "";
        let jsFetchError: string | null = null;

        try {
          const jsResponse = await fetch(jsUrl, {
            redirect: "follow",
            headers: {
              "User-Agent": "shipping-career-mcp-free-v1/1.1"
            }
          });

          jsStatus = jsResponse.status;
          jsText = await jsResponse.text();
        } catch (e: any) {
          jsFetchError = String(e?.message ?? e);
        }

        const queryPos = jsText.search(
          /function\s+queryCDFI|queryCDFI\s*=/i
        );

        const queryFunction =
          queryPos >= 0
            ? jsText.slice(
                Math.max(0, queryPos - 300),
                Math.min(jsText.length, queryPos + 6000)
              )
            : null;

        const ajaxSnippets =
          jsText.match(
            /.{0,300}(\$\.ajax|ajax\(|url\s*:|CDFIListOutput|StartDate|EndDate|SelLine).{0,800}/gi
          )?.slice(0, 30) ?? [];

        const variableSnippets =
          jsText.match(
            /.{0,300}(IndexServer1?|intypeserver).{0,500}/gi
          )?.slice(0, 20) ?? [];

        const serverScriptSource =
          scriptSources.find((src) => /\/server\.js(?:\?|$)/i.test(src)) ?? null;

        let serverJsUrl: string | null = null;
        let serverJsStatus: number | null = null;
        let serverJsText = "";
        let serverJsFetchError: string | null = null;

        if (serverScriptSource) {
          const originalServerUrl = new URL(serverScriptSource, r.url).toString();
          const candidates = [originalServerUrl];

          if (originalServerUrl.startsWith("http://")) {
            candidates.push(originalServerUrl.replace(/^http:\/\//i, "https://"));
          }

          for (const candidate of candidates) {
            try {
              const sr = await fetch(candidate, {
                redirect: "follow",
                headers: {
                  "User-Agent": "shipping-career-mcp-free-v1/1.1"
                }
              });

              serverJsUrl = candidate;
              serverJsStatus = sr.status;
              serverJsText = await sr.text();

              if (sr.ok) break;
            } catch (e: any) {
              serverJsUrl = candidate;
              serverJsFetchError = String(e?.message ?? e);
            }
          }
        }

        const combinedText = [html, jsText, serverJsText].join("\n");

        const assignmentSnippets =
          combinedText.match(
            /.{0,200}(?:var\s+)?(?:IndexServer1?|intypeserver)\s*=\s*[^;\r\n]{0,500}/gi
          )?.slice(0, 30) ?? [];

        const selLineOptions = Array.from(
          html.matchAll(/<input\b[^>]*\bname=["']SelLine["'][^>]*>/gi)
        )
          .slice(0, 40)
          .map((m) => {
            const tag = m[0];
            const value =
              tag.match(/\bvalue=["']([^"']*)["']/i)?.[1] ??
              tag.match(/\bvalue=([^\s>]+)/i)?.[1] ??
              null;
            const checked = /\bchecked\b/i.test(tag);
            const pos = m.index ?? 0;
            const nearby = html
              .slice(pos + tag.length, pos + tag.length + 220)
              .replace(/<script[\s\S]*?<\/script>/gi, " ")
              .replace(/<style[\s\S]*?<\/style>/gi, " ")
              .replace(/<[^>]+>/g, " ")
              .replace(/&nbsp;|&#160;/g, " ")
              .replace(/\s+/g, " ")
              .trim();

            return {
              value,
              checked,
              nearby
            };
          });

        return {
          content: [
            {
              type: "text",
              text: JSON.stringify(
                {
                  page_status: r.status,
                  page_final_url: r.url,
                  page_content_type: r.headers.get("content-type"),
                  html_length: html.length,
                  form_actions: formActions,
                  input_names: inputNames,
                  script_sources: scriptSources,
                  query_cdfi_snippets: queryCdfiSnippets,
                  js_url: jsUrl,
                  js_status: jsStatus,
                  js_fetch_error: jsFetchError,
                  js_length: jsText.length,
                  query_function: queryFunction,
                  ajax_snippets: ajaxSnippets,
                  variable_snippets: variableSnippets,
                  server_js_url: serverJsUrl,
                  server_js_status: serverJsStatus,
                  server_js_fetch_error: serverJsFetchError,
                  server_js_length: serverJsText.length,
                  assignment_snippets: assignmentSnippets,
                  sel_line_options: selLineOptions
                },
                null,
                2
              )
            }
          ]
        };
      } catch (e: any) {
        return {
          content: [
            {
              type: "text",
              text: JSON.stringify(
                {
                  error: String(e?.message ?? e),
                  stack: String(e?.stack ?? "")
                },
                null,
                2
              )
            }
          ],
          isError: true
        };
      }
    }
  );
  server.registerTool(
    "query_shipping_history",
    {
      description:
        "查询 UNCTAD 航运历史数据库。支持全球船队、海运贸易、造船、拆船、集装箱港口吞吐量和班轮连通性历史数据。",
      inputSchema: {
        dataset: z.enum([
          "merchant_fleet",
          "seaborne_trade",
          "shipbuilding",
          "ship_recycling",
          "container_port_throughput",
          "liner_connectivity"
        ]),

        economy: z
          .string()
          .optional()
          .describe(
            "经济体名称，例如 World、China、United States。除 liner_connectivity 外，不填写时默认 World。"
          ),

        category: z
          .string()
          .optional()
          .describe(
            "可选分类。merchant_fleet 对应 ship_type；seaborne_trade 对应 cargo_type。"
          ),

        start_date: z
          .string()
          .optional()
          .describe("开始日期，格式 YYYY-MM-DD"),

        end_date: z
          .string()
          .optional()
          .describe("结束日期，格式 YYYY-MM-DD"),

        limit: z
          .number()
          .int()
          .min(1)
          .max(1000)
          .default(100)
      }
    },

    async ({
      dataset,
      economy,
      category,
      start_date,
      end_date,
      limit
    }) => {
      const configs = {
        merchant_fleet: {
          table: "merchant_fleet_history",
          valueColumn: "dwt_thousand",
          categoryColumn: "ship_type"
        },

        seaborne_trade: {
          table: "seaborne_trade_history",
          valueColumn: "metric_tons_thousand",
          categoryColumn: "cargo_type"
        },

        shipbuilding: {
          table: "shipbuilding_history",
          valueColumn: "gross_tonnage",
          categoryColumn: null
        },

        ship_recycling: {
          table: "ship_recycling_history",
          valueColumn: "gross_tonnage",
          categoryColumn: null
        },

        container_port_throughput: {
          table: "container_port_throughput_history",
          valueColumn: "teu",
          categoryColumn: null
        },

        liner_connectivity: {
          table: "liner_connectivity_history",
          valueColumn: "lsci_index",
          categoryColumn: null
        }
      } as const;

      const config = configs[dataset];

      let selectedEconomy = economy;

      if (!selectedEconomy && dataset !== "liner_connectivity") {
        selectedEconomy = "World";
      }

      if (!selectedEconomy && dataset === "liner_connectivity") {
        return {
          content: [
            {
              type: "text",
              text:
                "liner_connectivity 必须指定 economy，例如 China、United States、Singapore。"
            }
          ],
          isError: true
        };
      }

      const categorySelect = config.categoryColumn
        ? `, ${config.categoryColumn} AS category`
        : "";

      let sql = `
        SELECT
          economy
          ${categorySelect},
          ${config.valueColumn} AS value,
          date,
          source
        FROM ${config.table}
        WHERE ${config.valueColumn} IS NOT NULL
      `;

      const bindings: any[] = [];

      if (selectedEconomy) {
        sql += ` AND economy = ?`;
        bindings.push(selectedEconomy);
      }

      if (config.categoryColumn && category) {
        sql += ` AND ${config.categoryColumn} = ?`;
        bindings.push(category);
      }

      if (start_date) {
        sql += ` AND date >= ?`;
        bindings.push(start_date);
      }

      if (end_date) {
        sql += ` AND date <= ?`;
        bindings.push(end_date);
      }

      sql += ` ORDER BY date DESC LIMIT ?`;
      bindings.push(limit);

      const result = await env.shipping_career_history
        .prepare(sql)
        .bind(...bindings)
        .all();

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(
              {
                dataset,
                economy: selectedEconomy,
                category: category ?? null,
                count: result.results.length,
                rows: result.results
              },
              null,
              2
            )
          }
        ]
      };
    }
  );
  server.registerTool(
    "query_whut_jobs",
    {
      description:
        "Query normalized Wuhan University of Technology (WHUT) career-market job postings stored in D1. Supports filters for target track, city, recommendation level, minimum personal-fit score, job nature, and company.",
      inputSchema: {
        target_track: z
          .string()
          .optional()
          .describe(
            "Optional normalized track, e.g. 航运运营/经营、港口运营/业务、船舶管理岸基、船厂/海工经营项目、船级社/检验。"
          ),

        city: z
          .string()
          .optional()
          .describe("Optional city filter, e.g. 上海市、宁波市、武汉市、舟山市。"),

        recommendation: z
          .string()
          .optional()
          .describe("Optional recommendation level, e.g. A-重点关注、B-值得跟踪。"),

        min_personal_fit_score: z
          .number()
          .min(0)
          .max(100)
          .default(0)
          .describe("Minimum personal-fit score, 0-100."),

        job_nature: z
          .string()
          .optional()
          .describe(
            "Optional job nature, e.g. shore_based、shipboard_oceangoing、shipboard_port_tug、shipboard_port_unknown、technical_design。"
          ),

        company: z
          .string()
          .optional()
          .describe("Optional partial company-name match."),

        limit: z
          .number()
          .int()
          .min(1)
          .max(200)
          .default(50)
      }
    },

    async ({
      target_track,
      city,
      recommendation,
      min_personal_fit_score,
      job_nature,
      company,
      limit
    }) => {
      const db = env.shipping_career_history;

      let sql = `
        SELECT
          p.source_job_id,
          p.employer_name,
          p.job_title,
          p.target_track,
          p.job_nature,
          p.recommendation,
          p.market_relevance_score,
          p.personal_fit_score,
          p.province,
          p.city,
          p.headcount,
          p.education,
          p.salary_min,
          p.salary_max,
          p.company_size,
          p.benefits,
          p.publish_time,
          p.school_name,
          p.school_platform_listed,
          p.on_campus_verified,

          CASE
            WHEN EXISTS (
              SELECT 1
              FROM career_campus_events e
              WHERE e.source = 'whut'
                AND e.employer_name = p.employer_name
                AND e.event_type = 'jobfair_official_unit_list'
            )
            THEN 1
            ELSE 0
          END AS official_jobfair_listed,

          (
            SELECT e.event_title
            FROM career_campus_events e
            WHERE e.source = 'whut'
              AND e.employer_name = p.employer_name
              AND e.event_type = 'jobfair_official_unit_list'
            ORDER BY e.event_date DESC
            LIMIT 1
          ) AS campus_event_title,

          (
            SELECT e.event_date
            FROM career_campus_events e
            WHERE e.source = 'whut'
              AND e.employer_name = p.employer_name
              AND e.event_type = 'jobfair_official_unit_list'
            ORDER BY e.event_date DESC
            LIMIT 1
          ) AS campus_event_date,

          (
            SELECT e.event_type
            FROM career_campus_events e
            WHERE e.source = 'whut'
              AND e.employer_name = p.employer_name
              AND e.event_type = 'jobfair_official_unit_list'
            ORDER BY e.event_date DESC
            LIMIT 1
          ) AS campus_evidence_type,

          p.last_seen_at
        FROM career_job_postings p
        WHERE p.source = 'whut'
          AND p.is_active = 1
          AND p.personal_fit_score >= ?
      `;

      const bindings: any[] = [min_personal_fit_score];

      if (target_track) {
        sql += ` AND target_track = ?`;
        bindings.push(target_track);
      }

      if (city) {
        sql += ` AND city = ?`;
        bindings.push(city);
      }

      if (recommendation) {
        sql += ` AND recommendation = ?`;
        bindings.push(recommendation);
      }

      if (job_nature) {
        sql += ` AND job_nature = ?`;
        bindings.push(job_nature);
      }

      if (company) {
        sql += ` AND employer_name LIKE ?`;
        bindings.push(`%${company}%`);
      }

      sql += `
        ORDER BY
          personal_fit_score DESC,
          market_relevance_score DESC,
          publish_time DESC
        LIMIT ?
      `;
      bindings.push(limit);

      const result = await db
        .prepare(sql)
        .bind(...bindings)
        .all();

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(
              {
                source: "whut",
                filters: {
                  target_track: target_track ?? null,
                  city: city ?? null,
                  recommendation: recommendation ?? null,
                  min_personal_fit_score,
                  job_nature: job_nature ?? null,
                  company: company ?? null,
                  limit
                },
                count: result.results.length,
                rows: result.results
              },
              null,
              2
            )
          }
        ]
      };
    }
  );
  server.registerTool(
    "analyze_job_market",
    {
      description:
        "Analyze the normalized WHUT shipping-related job market stored in D1. Returns market size, high-fit jobs, track/city/company distribution, salary sample statistics, campus-verification coverage, and whether trend analysis is currently supported by snapshot history.",
      inputSchema: {
        min_personal_fit_score: z
          .number()
          .min(0)
          .max(100)
          .default(0)
          .describe("Minimum personal-fit score included in the analysis."),

        job_nature: z
          .string()
          .default("shore_based")
          .describe(
            "Job nature to analyze. Default shore_based. Examples: shore_based, shipboard_oceangoing, shipboard_port_tug, shipboard_port_unknown, technical_design."
          ),

        target_track: z
          .string()
          .optional()
          .describe("Optional normalized target-track filter."),

        city: z
          .string()
          .optional()
          .describe("Optional exact city filter."),

        top_n: z
          .number()
          .int()
          .min(3)
          .max(30)
          .default(10)
          .describe("Number of top tracks, cities and employers to return.")
      }
    },

    async ({
      min_personal_fit_score,
      job_nature,
      target_track,
      city,
      top_n
    }) => {
      const db = env.shipping_career_history;

      let whereSql = `
        WHERE source = 'whut'
          AND is_active = 1
          AND personal_fit_score >= ?
          AND job_nature = ?
      `;

      const baseBindings: any[] = [
        min_personal_fit_score,
        job_nature
      ];

      if (target_track) {
        whereSql += ` AND target_track = ?`;
        baseBindings.push(target_track);
      }

      if (city) {
        whereSql += ` AND city = ?`;
        baseBindings.push(city);
      }

      const summary = await db
        .prepare(`
          SELECT
            COUNT(*) AS job_count,
            COUNT(DISTINCT employer_name) AS employer_count,
            SUM(CASE WHEN personal_fit_score >= 85 THEN 1 ELSE 0 END) AS high_fit_count,
            AVG(personal_fit_score) AS avg_personal_fit_score,
            SUM(CASE WHEN school_platform_listed = 1 THEN 1 ELSE 0 END) AS school_platform_listed_count,
            SUM(CASE WHEN on_campus_verified = 1 THEN 1 ELSE 0 END) AS on_campus_verified_count,

            SUM(
              CASE
                WHEN EXISTS (
                  SELECT 1
                  FROM career_campus_events e
                  WHERE e.source = 'whut'
                    AND e.employer_name = career_job_postings.employer_name
                    AND e.event_type = 'jobfair_official_unit_list'
                )
                THEN 1 ELSE 0
              END
            ) AS official_jobfair_listed_count,

            COUNT(
              DISTINCT CASE
                WHEN EXISTS (
                  SELECT 1
                  FROM career_campus_events e
                  WHERE e.source = 'whut'
                    AND e.employer_name = career_job_postings.employer_name
                    AND e.event_type = 'jobfair_official_unit_list'
                )
                THEN employer_name
                ELSE NULL
              END
            ) AS official_jobfair_employer_count,

            SUM(
              CASE
                WHEN personal_fit_score >= 85
                  AND EXISTS (
                    SELECT 1
                    FROM career_campus_events e
                    WHERE e.source = 'whut'
                      AND e.employer_name = career_job_postings.employer_name
                      AND e.event_type = 'jobfair_official_unit_list'
                  )
                THEN 1 ELSE 0
              END
            ) AS high_fit_official_jobfair_listed_count,

            ROUND(
              100.0 *
              SUM(
                CASE
                  WHEN EXISTS (
                    SELECT 1
                    FROM career_campus_events e
                    WHERE e.source = 'whut'
                      AND e.employer_name = career_job_postings.employer_name
                      AND e.event_type = 'jobfair_official_unit_list'
                  )
                  THEN 1 ELSE 0
                END
              ) / NULLIF(COUNT(*), 0),
              2
            ) AS official_jobfair_coverage_pct,

            ROUND(
              100.0 *
              SUM(
                CASE
                  WHEN personal_fit_score >= 85
                    AND EXISTS (
                      SELECT 1
                      FROM career_campus_events e
                      WHERE e.source = 'whut'
                        AND e.employer_name = career_job_postings.employer_name
                        AND e.event_type = 'jobfair_official_unit_list'
                    )
                  THEN 1 ELSE 0
                END
              )
              /
              NULLIF(
                SUM(CASE WHEN personal_fit_score >= 85 THEN 1 ELSE 0 END),
                0
              ),
              2
            ) AS high_fit_official_jobfair_coverage_pct,
            SUM(CASE WHEN salary_min IS NOT NULL AND salary_max IS NOT NULL THEN 1 ELSE 0 END) AS salary_sample_count,
            AVG(CASE
              WHEN salary_min IS NOT NULL AND salary_max IS NOT NULL
              THEN (salary_min + salary_max) / 2.0
              ELSE NULL
            END) AS avg_salary_midpoint
          FROM career_job_postings
          ${whereSql}
        `)
        .bind(...baseBindings)
        .first();

      const byTrack = await db
        .prepare(`
          SELECT
            target_track,
            COUNT(*) AS job_count,
            COUNT(DISTINCT employer_name) AS employer_count,
            AVG(personal_fit_score) AS avg_personal_fit_score
          FROM career_job_postings
          ${whereSql}
          GROUP BY target_track
          ORDER BY job_count DESC, avg_personal_fit_score DESC
          LIMIT ?
        `)
        .bind(...baseBindings, top_n)
        .all();

      const byCity = await db
        .prepare(`
          SELECT
            COALESCE(NULLIF(city, ''), '未知') AS city,
            COUNT(*) AS job_count,
            COUNT(DISTINCT employer_name) AS employer_count,
            AVG(personal_fit_score) AS avg_personal_fit_score
          FROM career_job_postings
          ${whereSql}
          GROUP BY COALESCE(NULLIF(city, ''), '未知')
          ORDER BY job_count DESC, avg_personal_fit_score DESC
          LIMIT ?
        `)
        .bind(...baseBindings, top_n)
        .all();

      const byEmployer = await db
        .prepare(`
          SELECT
            employer_name,
            COUNT(*) AS job_count,
            MAX(personal_fit_score) AS max_personal_fit_score,
            AVG(personal_fit_score) AS avg_personal_fit_score
          FROM career_job_postings
          ${whereSql}
          GROUP BY employer_name
          ORDER BY job_count DESC, max_personal_fit_score DESC
          LIMIT ?
        `)
        .bind(...baseBindings, top_n)
        .all();

      const salaryBands = await db
        .prepare(`
          SELECT
            CASE
              WHEN salary_min IS NULL OR salary_max IS NULL THEN 'unknown'
              WHEN ((salary_min + salary_max) / 2.0) < 7000 THEN '<7k'
              WHEN ((salary_min + salary_max) / 2.0) < 9000 THEN '7k-9k'
              WHEN ((salary_min + salary_max) / 2.0) < 11000 THEN '9k-11k'
              WHEN ((salary_min + salary_max) / 2.0) < 15000 THEN '11k-15k'
              ELSE '15k+'
            END AS salary_band,
            COUNT(*) AS job_count
          FROM career_job_postings
          ${whereSql}
          GROUP BY salary_band
          ORDER BY
            CASE salary_band
              WHEN '<7k' THEN 1
              WHEN '7k-9k' THEN 2
              WHEN '9k-11k' THEN 3
              WHEN '11k-15k' THEN 4
              WHEN '15k+' THEN 5
              ELSE 6
            END
        `)
        .bind(...baseBindings)
        .all();

      const snapshotCoverage = await db
        .prepare(`
          SELECT
            COUNT(DISTINCT snapshot_time) AS distinct_snapshot_times,
            MIN(snapshot_time) AS first_snapshot_time,
            MAX(snapshot_time) AS latest_snapshot_time,
            COUNT(*) AS snapshot_rows
          FROM career_job_snapshots
          WHERE source = 'whut'
        `)
        .first();

      const collectionRunCoverage = await db
        .prepare(`
          SELECT
            COUNT(*) AS successful_run_count,
            COUNT(DISTINCT started_at) AS distinct_successful_run_times,
            MIN(started_at) AS first_successful_run_time,
            MAX(started_at) AS latest_successful_run_time
          FROM career_collection_runs
          WHERE source = 'whut'
            AND status = 'success'
            AND candidate_records IS NOT NULL
        `)
        .first();

      const latestRun = await db
        .prepare(`
          SELECT
            collector_version,
            started_at,
            finished_at,
            candidate_records,
            snapshot_records,
            status
          FROM career_collection_runs
          WHERE source = 'whut'
          ORDER BY id DESC
          LIMIT 1
        `)
        .first();

      const successfulRunCount = Number(
        (collectionRunCoverage as any)?.successful_run_count ?? 0
      );

      const trendStatus =
        successfulRunCount >= 2
          ? {
              available: true,
              note:
                "At least two completed WHUT collection runs exist. Trend comparison is structurally possible, but each run must still have comparable collection coverage before interpreting hiring growth or decline."
            }
          : {
              available: false,
              note:
                "Only one completed WHUT collection run exists. Multiple snapshot_time values created during the same chunked/manual import do not count as independent labor-market observations. Do not infer hiring growth or decline yet."
            };

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(
              {
                source: "whut",
                filters: {
                  min_personal_fit_score,
                  job_nature,
                  target_track: target_track ?? null,
                  city: city ?? null,
                  top_n
                },
                summary,
                by_track: byTrack.results,
                by_city: byCity.results,
                by_employer: byEmployer.results,
                salary_bands: salaryBands.results,
                snapshot_coverage: snapshotCoverage,
                collection_run_coverage: collectionRunCoverage,
                latest_collection_run: latestRun,
                trend_status: trendStatus,
                evidence_note:
                  "school_platform_listed=1 only proves the job was listed on the WHUT employment platform. on_campus_verified=1 requires separate campus-event evidence."
              },
              null,
              2
            )
          }
        ]
      };
    }
  );
   server.registerTool(
    "analyze_dry_bulk_cycle",
    {
      description:
        "基于 D1 真实数据分析全球干散货航运周期。严格区分短期景气、中期同年份供需、当前供给动量和前瞻供给风险，不使用错位年份直接比较。",
      inputSchema: {
        bdi_months: z
          .number()
          .int()
          .min(12)
          .max(120)
          .default(60)
          .describe("最新月之前的历史月数，默认60个月")
      }
    },

    async ({ bdi_months }) => {
      const db = env.shipping_career_history;

      const pctChange = (latest: number, previous: number) => {
        if (!previous) return null;
        return ((latest - previous) / previous) * 100;
      };

      const average = (values: number[]) => {
        if (!values.length) return null;
        return values.reduce((a, b) => a + b, 0) / values.length;
      };

      // --------------------------------------------------
      // 1. 短期景气：BDI
      // --------------------------------------------------

      const bdiResult = await db
        .prepare(`
          SELECT value, date, source
          FROM market_history
          WHERE metric = 'BDI_monthly'
          ORDER BY date DESC
          LIMIT ?
        `)
        .bind(bdi_months + 1)
        .all();

      const bdiRows = bdiResult.results as any[];

      const latestBdi = bdiRows[0] ?? null;

      const today = new Date().toISOString().slice(0, 10);
      const valid = (r: any) => {
        if (!r || !/^\d{4}-\d{2}-\d{2}$/.test(r.date) || r.date > today) return false;
        const stamp = Date.parse(r.date);
        return Number.isFinite(stamp) && new Date(stamp).toISOString().startsWith(r.date)
          && Number.isFinite(r.value) && r.value > 0 && Boolean(r.source?.trim());
      };
      const month = (date: string) => Number(date.slice(0,4))*12 + Number(date.slice(5,7));
      const windowBefore = (size: number): number[] => {
        const rows = bdiRows.slice(0, size + 1);
        if (rows.length !== size + 1 ||
            !rows.every((r,i) => valid(r) && month(rows[0].date) - month(r.date) === i)) return [];
        return rows.slice(1).map(r => r.value);
      };
      const prior12 = windowBefore(12);
      const prior60 = windowBefore(60);
      const history = windowBefore(bdi_months);
      const bdi12Avg = average(prior12);
      const bdi60Avg = average(prior60);
      const bdiVs12 = bdi12Avg ? pctChange(latestBdi.value, bdi12Avg) : null;
      const percentile = history.length ? 100 * history.reduce((sum, v) =>
        sum + (v < latestBdi.value ? 1 : v === latestBdi.value ? 0.5 : 0), 0) / history.length : null;
      const bdiStatus = !valid(latestBdi) ? "invalid_or_missing"
        : month(today) - month(latestBdi.date) > 2 ? "data_stale"
        : !prior12.length ? "incomplete_window" : "ok";
      const annual = (rows: any[]) => rows.length === 2 && rows.every(valid)
        && rows[0].date.slice(5) === rows[1].date.slice(5)
        && month(rows[0].date) - month(rows[1].date) === 12;

      let shortTermStage = "数据不足";

      if (bdiStatus === "ok" && bdiVs12 !== null) {
        if (bdiVs12 > 15) {
          shortTermStage = "偏强";
        } else if (bdiVs12 > 5) {
          shortTermStage = "温和偏强";
        } else if (bdiVs12 >= -5) {
          shortTermStage = "中性";
        } else if (bdiVs12 >= -15) {
          shortTermStage = "温和偏弱";
        } else {
          shortTermStage = "偏弱";
        }
      }

      // --------------------------------------------------
      // 2. 当前散货船队供给动量
      //    例如：2025 → 2026
      // --------------------------------------------------

      const currentFleetResult = await db
        .prepare(`
          SELECT dwt_thousand AS value, date, source
          FROM merchant_fleet_history
          WHERE economy = 'World'
            AND ship_type = 'Bulk carriers'
          ORDER BY date DESC
          LIMIT 2
        `)
        .all();

      const currentFleetRows =
        currentFleetResult.results as any[];

      const currentFleetGrowth =
        annual(currentFleetRows)
          ? pctChange(
              Number(currentFleetRows[0].value),
              Number(currentFleetRows[1].value)
            )
          : null;

      // --------------------------------------------------
      // 3. 最新可得干货贸易数据
      // --------------------------------------------------

      const tradeResult = await db
        .prepare(`
          SELECT metric_tons_thousand AS value, date, source
          FROM seaborne_trade_history
          WHERE economy = 'World'
            AND cargo_type = 'Dry cargo loaded'
          ORDER BY date DESC
          LIMIT 2
        `)
        .all();

      const tradeRows = tradeResult.results as any[];

      const tradeGrowth =
        annual(tradeRows)
          ? pctChange(
              Number(tradeRows[0].value),
              Number(tradeRows[1].value)
            )
          : null;

      // --------------------------------------------------
      // 4. 关键修正：
      //    用与贸易完全相同年份的散货船队数据
      //
      //    如果贸易是：
      //    2023 → 2024
      //
      //    就只比较：
      //    2023 → 2024 Bulk carrier fleet
      // --------------------------------------------------

      let alignedFleetRows: any[] = [];

      if (annual(tradeRows)) {
        const alignedFleetResult = await db
          .prepare(`
            SELECT dwt_thousand AS value, date, source
            FROM merchant_fleet_history
            WHERE economy = 'World'
              AND ship_type = 'Bulk carriers'
              AND date IN (?, ?)
            ORDER BY date DESC
          `)
          .bind(
            tradeRows[0].date,
            tradeRows[1].date
          )
          .all();

        alignedFleetRows =
          alignedFleetResult.results as any[];
      }

      const fleetByDate = new Map(
        alignedFleetRows.map((r) => [
          String(r.date),
          Number(r.value)
        ])
      );

      const tradeLatestDate =
        tradeRows[0]?.date ?? null;

      const tradePreviousDate =
        tradeRows[1]?.date ?? null;

      const alignedFleetLatest =
        tradeLatestDate
          ? fleetByDate.get(String(tradeLatestDate))
          : undefined;

      const alignedFleetPrevious =
        tradePreviousDate
          ? fleetByDate.get(String(tradePreviousDate))
          : undefined;

      const alignedFleetGrowth =
        annual(alignedFleetRows) && alignedFleetLatest !== undefined &&
        alignedFleetPrevious !== undefined
          ? pctChange(
              alignedFleetLatest,
              alignedFleetPrevious
            )
          : null;

      // --------------------------------------------------
      // 5. 同年份供需差
      // --------------------------------------------------

      const alignedSupplyDemandGap =
        tradeGrowth !== null &&
        alignedFleetGrowth !== null
          ? tradeGrowth - alignedFleetGrowth
          : null;

      let mediumTermStage = "数据不足";

      if (alignedSupplyDemandGap !== null) {
        if (alignedSupplyDemandGap > 2) {
          mediumTermStage =
            "需求增长明显快于船队增长";
        } else if (alignedSupplyDemandGap > 0.5) {
          mediumTermStage =
            "需求增长略快于船队增长";
        } else if (
          alignedSupplyDemandGap >= -0.5
        ) {
          mediumTermStage =
            "供需增速基本匹配";
        } else if (
          alignedSupplyDemandGap >= -2
        ) {
          mediumTermStage =
            "船队增长略快于需求";
        } else {
          mediumTermStage =
            "船队增长明显快于需求";
        }
      }

      // --------------------------------------------------
      // 6. CDFI 最新快照
      // --------------------------------------------------

      const cdfiResult = await db
        .prepare(`
          SELECT value, date, source
          FROM market_history
          WHERE metric = 'CDFI_composite'
          ORDER BY date DESC
          LIMIT 1
        `)
        .all();

      const cdfi =
        (cdfiResult.results as any[])[0] ?? null;

      // --------------------------------------------------
      // 7. 全球造船 / 拆船背景
      //    注意：不是 Bulk carriers 专属
      // --------------------------------------------------

      const buildingResult = await db
        .prepare(`
          SELECT gross_tonnage AS value, date, source
          FROM shipbuilding_history
          WHERE economy = 'World'
          ORDER BY date DESC
          LIMIT 1
        `)
        .all();

      const shipbuilding =
        (buildingResult.results as any[])[0] ??
        null;

      const recyclingResult = await db
        .prepare(`
          SELECT gross_tonnage AS value, date, source
          FROM ship_recycling_history
          WHERE economy = 'World'
          ORDER BY date DESC
          LIMIT 1
        `)
        .all();

      const recycling =
        (recyclingResult.results as any[])[0] ??
        null;

      // --------------------------------------------------
      // 8. 综合判断
      //
      // 不再轻易输出“全面扩张”
      // 因为我们还缺：
      // Orderbook / Fleet
      // ton-mile
      // 最新实时需求
      // --------------------------------------------------

      const recentBalance = alignedSupplyDemandGap !== null &&
        month(today) - month(tradeLatestDate) <= 24;
      let overallStage =
        "信号分化，暂不确认全面扩张";

      if (
        shortTermStage === "偏强" &&
        recentBalance && alignedSupplyDemandGap !== null &&
        alignedSupplyDemandGap > 0.5
      ) {
        overallStage =
          "短期偏强，同期干货装载量增速高于船队增速；但前瞻证据不足，暂不确认全面扩张";
      } else if (
        shortTermStage === "偏弱" &&
        recentBalance && alignedSupplyDemandGap !== null &&
        alignedSupplyDemandGap < -0.5
      ) {
        overallStage =
          "短期偏弱，同期船队增速高于干货装载量增速";
      } else if (
        shortTermStage === "偏强"
      ) {
        overallStage =
          "短期景气偏强，但中期供需信号尚不足";
      }

      // --------------------------------------------------
      // 9. 输出
      // --------------------------------------------------

      const result = {
        analysis_date: today,
        overall_stage: bdiStatus === "ok" ? overallStage : "BDI 不可用于当前判断，保留历史数据",


        short_term_market: {
          stage: shortTermStage,

          bdi: {
            latest: latestBdi,
            status: bdiStatus,
            prior_months_requested: bdi_months,
            historical_percentile_pct: percentile,
            baseline: "均值和分位均排除最新月，缺月不补齐。过期数据仅供历史对照。",

            average_12m: bdi12Avg,
            average_60m: bdi60Avg,
            vs_12m_average_pct: bdiVs12
          },

          cdfi_latest: cdfi,
          cdfi_status: !valid(cdfi) ? "invalid_or_missing" :
            Date.parse(today) - Date.parse(cdfi.date) > 14 * 86400000 ? "data_stale" : "ok",

          interpretation:
            "这一层反映当前/短期运价景气，不直接代表中长期供需周期。"
        },

        medium_term_supply_demand: {
          stage: mediumTermStage,
          eligible_for_current_summary: recentBalance,

          comparison_period: {
            from: tradePreviousDate,
            to: tradeLatestDate
          },

          dry_cargo_trade: {
            previous: tradeRows[1] ?? null,
            latest: tradeRows[0] ?? null,
            growth_pct: tradeGrowth
          },

          bulk_carrier_fleet_same_period: {
            previous:
              alignedFleetPrevious !== undefined
                ? {
                    value:
                      alignedFleetPrevious,
                    date:
                      tradePreviousDate
                  }
                : null,

            latest:
              alignedFleetLatest !== undefined
                ? {
                    value:
                      alignedFleetLatest,
                    date:
                      tradeLatestDate
                  }
                : null,

            growth_pct:
              alignedFleetGrowth
          },

          supply_demand_gap_pct_points:
            alignedSupplyDemandGap,

          interpretation:
            "同年干货装载量增速减散货船队载重吨增速。装载量是代理指标，无法反映运输距离。"
        },

        current_supply_momentum: {
          latest:
            currentFleetRows[0] ?? null,

          previous:
            currentFleetRows[1] ?? null,

          growth_pct:
            currentFleetGrowth,

          interpretation:
            "最近两个连续年度的船队增速，不能与错期需求相减。"
        },

        forward_supply_risk: {
          status:
            "数据仍不完整",

          global_shipbuilding_background:
            shipbuilding,

          global_ship_recycling_background:
            recycling,

          missing_critical_data: [
            "Bulk carrier Orderbook",
            "Orderbook / Fleet ratio",
            "Bulk carrier deliveries",
            "Bulk carrier demolition",
            "长期分船型 ton-mile"
          ],

          interpretation:
            "缺少Orderbook和分船型交付/拆船后，不能可靠判断未来1—3年的新增运力压力。"
        },

        data_alignment: {
          freight_market_as_of:
            latestBdi?.date ?? null,

          cdfi_as_of:
            cdfi?.date ?? null,

          latest_trade_as_of:
            tradeLatestDate,

          latest_fleet_as_of:
            currentFleetRows[0]?.date ?? null,

          aligned_supply_demand_period:
            tradePreviousDate &&
            tradeLatestDate
              ? `${tradePreviousDate} -> ${tradeLatestDate}`
              : null,

          warning:
            "不同频率和不同年份的数据不直接做供需差计算。"
        },

        facts: {
          bdi_latest:
            latestBdi,

          bdi_vs_12m_average_pct:
            bdiVs12,

          dry_cargo_trade_growth_pct:
            tradeGrowth,

          aligned_bulk_fleet_growth_pct:
            alignedFleetGrowth,

          latest_bulk_fleet_growth_pct:
            currentFleetGrowth
        },

        inference: {
          short_term:
            shortTermStage,

          medium_term:
            mediumTermStage,

          overall:
            bdiStatus === "ok" ? overallStage : "BDI 不可用于当前判断，保留历史数据"
        },

        unknowns: [
          `干货装载量最新记录为 ${tradeLatestDate ?? "未知"}，不能代表即时货量。`,
          "缺少干散货长期ton-mile，无法完整衡量绕航导致的有效需求。",
          "缺少Bulk carrier Orderbook / Fleet历史与当前序列。",
          "全球shipbuilding和ship_recycling并非散货船专属，只能作为行业资本周期背景。"
        ],

        scenarios: {
          bullish: {
            trigger: [
              "BDI持续高于12个月均值",
              "最新需求数据继续快于同年份船队增速",
              "ton-mile增长",
              "Orderbook/Fleet保持可控",
              "有效运力继续收紧"
            ],

            implication:
              "届时才有更充分证据将周期判断上调至明确扩张。"
          },

          base: {
            trigger: [
              "BDI维持中高位波动",
              "需求和船队保持大体匹配",
              "新增运力压力没有显著失控"
            ],

            implication:
              "表现为结构性偏强和船型/航线分化，而非全面超级周期。"
          },

          bearish: {
            trigger: [
              "船队和交付增速明显超过需求",
              "BDI持续跌破12个月均值",
              "Orderbook压力上升",
              "吨海里需求回落"
            ],

            implication:
              "周期向供给过剩和下行阶段移动。"
          }
        },

        confidence: {
          short_term:
            bdiStatus === "ok" ? "medium" : "low",

          medium_term:
            recentBalance
              ? "medium"
              : "low",

          forward_1_3y:
            "low",

          overall:
            recentBalance && bdiStatus === "ok" ? "medium" : "low"
        }
      };

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(
              result,
              null,
              2
            )
          }
        ]
      };
    }
  );
    return server;
}

export default {
  fetch(request, env, ctx) {
    const url = new URL(request.url);

    if (url.pathname === "/") {
      return new Response(
        "Shipping Career Decision MCP — Free V1\nMCP endpoint: /mcp\n",
        {headers: {"content-type": "text/plain; charset=utf-8"}}
      );
    }

    return createMcpHandler(() => createServer(env), {
      route: "/mcp",
      responseMode: "auto"
    })(request, env, ctx);
  },

  async scheduled(controller, env: any, ctx) {
    const data = await getCdfiSnapshot();

    if (!data.date) {
      throw new Error("CDFI snapshot has no date");
    }

    const rows = [
      ["CDFI_composite", data.composite_index],
      ["CDFI_composite_change", data.composite_change],
      ["CDFI_iron_ore", data.iron_ore_index],
      ["CDFI_iron_ore_change", data.iron_ore_change],
      ["CDFI_coal", data.coal_index],
      ["CDFI_coal_change", data.coal_change],
      ["CDFI_grain", data.grain_index],
      ["CDFI_grain_change", data.grain_change],
      ["CDFI_nickel", data.nickel_index],
      ["CDFI_nickel_change", data.nickel_change]
    ];

    for (const [metric, value] of rows) {
      if (value === null || value === undefined) continue;

      await env.shipping_career_history
        .prepare(`
          INSERT INTO market_history (metric, value, date, source)
          VALUES (?, ?, ?, ?)
          ON CONFLICT(metric, date)
          DO UPDATE SET
            value = excluded.value,
            source = excluded.source,
            created_at = CURRENT_TIMESTAMP
        `)
        .bind(metric, value, data.date, data.source)
        .run();
    }

    console.log(`Scheduled CDFI saved: ${data.date}`);
  }
} satisfies ExportedHandler;

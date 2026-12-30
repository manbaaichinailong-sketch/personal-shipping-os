# 航运职业选择辅助决策系统（PSOS）

从航运细分市场的周期变化出发，筛选值得关注的岗位，再结合招聘要求与个人条件，判断哪些岗位值得进入、何时进入以及能否进入。

**Personal Shipping OS**

一个面向个人航运职业决策的研究型系统。当前重点不是对预设职业方向做统一加权打分，而是先判断外部现实与分市场周期，再生成值得关注的机会节点与岗位族，最后用招聘证据和个人匹配做进入性验证。

## 核心决策链

```text
事实与数据
→ 时代 / 宏观背景
→ Global Shipping Structural Regime
→ 分市场周期（Dry Bulk / Container / Tanker / Gas / Shipbuilding）
→ 周期位置与证据置信度
→ 历史转移机制 / 前瞻情景
→ Opportunity Nodes
→ Role Families
→ 招聘市场验证
→ 岗位基本面 / 平台资源
→ Personal Fit / 可进入性
→ 最终决策
```

### 关键原则

1. **外部现实先于个人偏好。** Personal Fit 不能用来证明某个行业或岗位本身值得进入。
2. **周期位置必须由数据判断。** 缺少关键供需、Orderbook、deliveries、demolition、ton-mile 或有效运力数据时，降低 confidence 或返回 `UNKNOWN`。
3. **不同分市场独立判断。** 不用 BDI 代表整个航运行业，也不把干散货、集装箱、油轮、气体船和造船简单混成一个周期。
4. **不同口径不强行合并。** DWT / TEU / CGT / vessel-count 以及不同 denominator 的 Orderbook/Fleet 比例保持分离。
5. **Observed / Forecast / Scenario 分层。** 预测、情景和已观测事实不能互相冒充。
6. **招聘数据是验证层，不是起点。** 先由周期和机会模型生成岗位族，再去招聘市场验证真实需求。
7. **Personal Fit 是下游约束。** 用于回答“好岗位但难进入”与“容易进入但岗位一般”的差异，而不是一开始决定研究什么岗位。

---

## 当前系统结构

### 1. Historical Data Layer

D1 中已维护多类历史数据：

- `market_history`
- `merchant_fleet_history`
- `seaborne_trade_history`
- `shipbuilding_history`
- `ship_recycling_history`
- `container_port_throughput_history`
- `liner_connectivity_history`

用途：长期结构、历史周期对照和数据一致性检查。

### 2. Cycle Evidence Database

核心文件：

```text
p0_shipping_cycle_evidence_v3.sql
```

当前 Evidence DB 保存：

- source / source tier
- segment / subsegment
- metric
- value / range / qualifier
- unit / basis
- observation date / period
- observed / estimate / forecast / scenario
- canonical status
- freshness
- confidence

目标不是“多收数字”，而是保留每个结论的证据边界。

### 3. Canonical Metric Layer

核心文件：

```text
canonical_metric_layer_v01.sql
```

主要视图：

```text
v_cycle_evidence_classified
v_cycle_metric_canonical
v_cycle_metric_cross_validation
v_cycle_metric_scenarios
v_cycle_metric_forecasts
v_cycle_metric_stale
v_cycle_metric_quality_summary
v_cycle_metric_basis_conflicts
```

Canonical 选择按：

```text
segment + subsegment + metric + unit + basis
```

分区，防止不同口径直接竞争或平均。

### 4. Segment Cycle Engine

现役基线：

```text
segment_cycle_engine_v011_patch.sql
```

V0.1.1 已能输出：

- cycle position
- confidence
- position basis
- orderbook qualifier / basis
- rationale

但 V0.1.1 仍包含规则硬编码，尤其 Container 的 `MIXED` 还不是由完整 block-state 组合自动推导。

正在迁移到：

```text
segment_cycle_engine_v02.sql
```

V0.2 目标：

```text
Demand Block
+ Nominal Supply Block
+ Effective Supply Block
+ Market Confirmation Block
→ State Machine
→ TIGHTENING / BALANCED / LOOSENING / MIXED / UNKNOWN
```

### 5. Recruitment Intelligence

核心 schema：

```text
career_job_schema_v03.sql
```

主要表：

```text
career_employers
career_job_postings
career_job_snapshots
career_campus_events
career_collection_runs
```

WHUT 数据用于回答：

- 某岗位族是否真实招聘
- 哪些公司出现过
- 是否在校招平台 / 双选会名单中出现
- 城市、薪资、学历和岗位数量如何
- 后续是否能形成时间序列

**注意：** `personal_fit_score` 与旧版 `recommendation` 当前保留用于兼容历史数据，但不应再作为上游机会生成器。

---

## Legacy 说明

以下逻辑属于早期原型，不再作为主决策链：

```text
score_three_career_paths
demo_score
PATHS / 三方向统一权重评分
```

它们曾用于验证 MCP 与数据接口是否能工作，但把“行业基本面、招聘、个人匹配”放进同一个分数，会破坏当前的因果顺序。

旧 `src/server.ts` 目前仍保留这些接口，因此仓库正在进行 V2 主服务迁移。迁移完成前，不应把 `score_three_career_paths` 的结果视为 Personal Shipping OS 的最终职业判断。

---

## 推荐开发顺序

```text
P0  Segment Cycle Engine V0.2
    ↓
P1  MCP 接入 Cycle Evidence / Canonical / Cycle State
    ↓
P2  Historical Transition / Opportunity Node Layer
    ↓
P3  Role Family → Recruitment Validation
    ↓
P4  Personal Fit / Platform / Entry Difficulty
    ↓
P5  Shipbuilding 独立周期与机会模块
```

Tanker / Gas 数据可继续保存，但在当前个人岸基职业主线中暂不作为最高优先级开发对象。

---

## 技术栈

- TypeScript
- Cloudflare Workers
- Cloudflare D1
- MCP
- PowerShell 数据采集 / 导入脚本
- SQLite / SQL views

### 开发

```bash
npm install
npm run dev
```

### 入口与部署（2026-12-27 收尾确认）

现役 V2 入口是 `src/server_v221.ts`（2.2.1-alpha，含 JD-aware recruitment validator）。
`src/server_v2.ts` / `src/server_v21.ts` / `src/server_v22.ts` 为 legacy，仅保留作历史对照，不要再往里加功能。

| 配置 | 入口 | 用途 |
|---|---|---|
| `wrangler.jsonc` | `src/server.ts`（V1） | 现有正式 Worker + 工作日 CDFI cron；`npm run deploy` 部署的是它，不是 V2 |
| `wrangler.v221.jsonc` | `src/server_v221.ts` | 本地开发（remote D1 binding） |
| `wrangler.v221.deploy.jsonc` | `src/server_v221.ts` | V2.2.1 Alpha 部署配置（无 remote 标记） |
| `wrangler.v2.jsonc` / `wrangler.v2.deploy.jsonc` | `src/server_v22.ts`（legacy） | V2.2 历史 Alpha，不要再部署 |

合并到 `main` 只确立代码基线，不等于线上切换。正式切换（入口、MCP 鉴权、D1 视图安装、CDFI cron 去留）需单独决策批准，清单见 `docs/MIGRATION_V2.md` Step 6。

---

## 当前项目状态

当前项目已经不是最初的 “Free V1 三岗位评分 demo”。

更准确的定位是：

> **Personal Shipping OS — 一个以航运周期证据、机会传导和招聘验证为核心的个人职业决策研究系统。**

当前最重要的工程任务不是继续增加岗位权重，而是让 MCP 主服务完全切换到新决策链，并保证每个周期结论都能追溯到 Evidence → Canonical Metric → Block State → Cycle Position。
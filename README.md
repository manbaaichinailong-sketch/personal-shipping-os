
# Shipping Career Decision MCP — Free V1

一个零付费数据订阅的航运职业决策 MCP 原型，目标是让 ChatGPT/其他 MCP 客户端可以：

1. 自动读取免费的公开宏观数据；
2. 读取历史序列做周期对比；
3. 对三个职业主方向做统一评分；
4. 缺失数据时降低 coverage / confidence，而不是把缺失数据当成 0；
5. 未来直接扩展 BDI/SCFI/Clarksons/招聘数据等来源。

## 三个方向

- 大型船东：航运 / 航次运营
- 大型船厂：船舶经营 / 项目管理
- 大型港口：船舶计划 / 生产运营

## 当前工具

### `get_free_macro_snapshot`
自动读取 World Bank 免费公开 API，形成宏观底座。

### `get_world_bank_indicator`
读取某个 World Bank 指标的最新公开值。

示例指标：
- `NY.GDP.MKTP.KD.ZG`：GDP growth (annual %)
- `NV.IND.TOTL.KD.ZG`：Industry value added growth
- `NE.TRD.GNFS.ZS`：Trade (% of GDP)

### `get_world_bank_history`
读取 3—30 年历史数据，用来做周期比较。

### `get_metric_guide`
返回职业评分需要监测的全部指标。

### `score_three_career_paths`
把最新数据归一化为 `[-1, 1]` 后评分。

**注意：** 这个评分不是“录取概率”或“收益率预测”，而是决策辅助评分。

### `demo_score`
只用于确认服务器和 MCP 调用工作正常。里面的数据不是实时事实。

---

# 0 元部署：Cloudflare Workers

Cloudflare 官方当前推荐新建无状态 MCP Server 时使用 `createMcpHandler()` + Streamable HTTP。

## 1. 准备

需要：
- 一个免费 Cloudflare 账号
- Node.js
- npm

## 2. 安装依赖

在本目录运行：

```bash
npm install
```

## 3. 本地测试

```bash
npm run dev
```

终端会显示本地地址，例如：

```text
http://localhost:8787
```

MCP 地址就是：

```text
http://localhost:8787/mcp
```

可用 MCP Inspector 测试：

```bash
npx @modelcontextprotocol/inspector@latest
```

然后连接 `http://localhost:8787/mcp`，执行 `List Tools`。

## 4. 登录 Cloudflare

```bash
npx wrangler login
```

浏览器授权即可。

## 5. 免费部署

```bash
npm run deploy
```

部署完成后得到类似：

```text
https://shipping-career-mcp-free-v1.<你的子域>.workers.dev
```

你的 MCP URL：

```text
https://shipping-career-mcp-free-v1.<你的子域>.workers.dev/mcp
```

---

# 接入 ChatGPT

如果你的 ChatGPT Plus 网页端已经开放 **Developer mode / 自定义 MCP**，把上面的 `/mcp` URL 添加进去。

如果当前账号界面还没开放，也不用改代码：
- 先用 MCP Inspector 验证；
- 服务器照样免费运行；
- 后续账号开放后直接填 URL。

---

# V1 的限制

免费版目前**不会伪装成拥有这些付费数据**：

- Clarksons SIN / World Fleet Register
- Baltic Exchange 的部分授权指数数据
- 高精度船型级 Fleet / Orderbook
- 完整招聘市场数据库

这些后面通过 provider/tool 插件扩展即可。

V1 主要验证：
- 数据接口能否持续访问
- MCP 能否稳定连接
- 三岗位评分逻辑是否好用
- 哪些免费数据真的值得长期保留

---

# 下一版建议

Free V1.1 优先增加：
1. 中国交通运输部港口月度数据抓取
2. 中国造船行业官方月/季度数据
3. UNCTAD 海运贸易/班轮连接度数据
4. 招聘岗位统计（只用公开页面/用户提供来源）
5. 指标自动归一化与历史分位数
6. 3—5年基准/乐观/悲观情景评分

这样才会从“能连接”升级成真正可持续更新的职业决策系统。

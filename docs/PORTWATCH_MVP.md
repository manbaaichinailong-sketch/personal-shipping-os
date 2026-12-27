# IMF PortWatch 咽喉要道证据层 MVP

状态：2026-12-27 已部署 Alpha（建表、回填 81,508 行、周三 cron）；PR #4 审查缺陷已修复（见下）。
关联：Issue #3（提案与 ChatGPT 复核）、`docs/MIGRATION_V2.md` Step 6（正式切换清单）。

## 定位

只进证据层，不进周期评分。PortWatch 补的是 PSOS 缺的高频实物流量证据：
28 个咽喉要道每日观测通行量与估算运量（集装箱/干散货/杂货/滚装/油轮）。
跑 4–8 周并通过下方事件验证后，才讨论是否进 canonical metrics。

来源引用：Sources: Kpler; UN Global Platform; IMF PortWatch (portwatch.imf.org)。
个人研究使用；若未来收费或再分发原始数据，先联系 copyright@imf.org。

## 组件

| 文件 | 作用 |
|---|---|
| `portwatch_chokepoint_v01.sql` | D1 表：latest、append-only 历史版本、ingest runs |
| `src/portwatch.ts` | 抓取、校验、新鲜度、汇总、ingest、只读查询 |
| `src/server_v221.ts` | 新增只读工具 `get_chokepoint_status` + 唯一 scheduled handler |
| `wrangler.v221.deploy.jsonc` | cron `0 0 * * WED`（周三 08:00 北京时间，周二 ET 发布之后） |
| `scripts/portwatch_backfill.mjs` | 生成幂等回填 SQL（默认自 2019-01-01） |
| `tests/portwatch.test.mjs` | 离线测试：校验、分页去重、新鲜度窗口、汇总、ingest 幂等 |

## 数据护栏（实现内建）

1. 运量是吃水推算估算值：工具只输出 7/28 日均值与相对变化，附口径警告。
2. 通行量是观测值：霍尔木兹、曼德、苏伊士、刻赤标注 AIS 盲区风险，
   下降不得直接归因为封航。
3. 历史修订留版本：history 表按 (portid, date, run_id) 只记新增/修订，
   可回放任一时点实际可得的 vintage；首次回填只能做事后验证。
4. 新鲜度按发布窗口判：周二发布、数据至上周日，健康滞后 3–9 天；
   漏一期 `SOURCE_NOT_UPDATED`，漏两期 `STALE_UNKNOWN`，无数据 `NO_DATA`。
   不用固定 10 天门槛（会把正常周更节奏误判为失效）。
5. 缺行与零值分开：窗口覆盖率 <75% 时变化率返回 null（UNKNOWN），
   不用几天均值冒充证据。
6. 防重复计数：工具输出明示不得跨咽喉求和，同一条船过苏伊士又过曼德
   是一次航行不是两份运量。
7. 覆盖断点：马六甲 2021-11 覆盖扩大已标注，跨断点同比带警告。
8. 抓取失败保留旧数据：ingest 失败记 run 状态并抛错，不清空 latest；
   重跑幂等。

## 启用步骤（需单独批准，涉及线上 D1 与部署）

```powershell
# 1. 建表
npx wrangler d1 execute shipping-career-history --remote --file=portwatch_chokepoint_v01.sql
# 2. 回填历史（生成 SQL 后执行；约 8 万行）
node scripts/portwatch_backfill.mjs --from 2019-01-01 --out portwatch_backfill.sql
npx wrangler d1 execute shipping-career-history --remote --file=portwatch_backfill.sql
# 3. 部署 Alpha（同时启用每周三 cron）
npx wrangler deploy --config wrangler.v221.deploy.jsonc
# 4. 冒烟：调用 get_chokepoint_status（无参 / portid / segment 各一次）
```

注意：正式切换前清单见 MIGRATION_V2 Step 6；Alpha 部署不等于正式入口
切换，默认 `wrangler.jsonc` 仍是 V1 + CDFI cron。

## MCP 鉴权

`/mcp` 要求 `Authorization: Bearer <MCP_AUTH_TOKEN>`（Worker secret，
fail-closed：未配置返回 503，无/错 token 返回 401）。轮换：
`wrangler secret put MCP_AUTH_TOKEN --config wrangler.v221.deploy.jsonc`
后更新各 MCP 客户端配置。根路径 `/` 仅返回版本信息，不含数据。

## 审查缺陷修复（2026-12-27）

- 历史版本恢复：`get_chokepoint_status` 新增 `as_of` 参数，按 history
  表回放该时点实际可得的 vintage（回填行 observed_at 为回填日，
  此前时点返回 NO_DATA，属实标注而非伪造当年版本）。
- 重复回填：回填脚本 history 插入加守卫（与 latest 相同不写），
  重新生成再执行不再重复记 history；rows_changed 由实际写入数计算。
- 分页完整性：抓取先查源端 count，唯一行数不一致直接失败保留旧数据；
  处理 exceededTransferLimit，排序加 ObjectId 稳定分页。
- 新鲜度：未来日期标 INVALID_FUTURE 不再算 CURRENT；ingest 健康
  （OK/FETCH_FAILED/NO_RUNS）与来源新鲜度分开返回，抓取失败不被
  仍 CURRENT 的数据掩盖。

## 事件验证（进评分前必须过）

- 2021-03 苏伊士长赐号：苏伊士通行骤降后反弹。
- 2023-12 起红海绕行：苏伊士+曼德下降、好望角上升。
- 2023–2024 巴拿马干旱：巴拿马通行下降。
- 2026 霍尔木兹异常：区分真实下降与 AIS 盲区，验证标注。

方向与量级合理才算通过；不要求预测运价。信号对不上或修订幅度
大到相对变化不可信，则停在证据层，不追加投入。

2026-12-27 本地实测（回填 2020-01-01 起 71,288 行入 SQLite 后查询，
日均观测通行量；为当前 vintage 的事后验证，非当年可得版本）：

| 事件 | 对照 | 结果 |
|---|---|---|
| 长赐号堵苏伊士 | 2021-03-16~22 → 03-23~29 | 53.9 → 16.4（-70%） |
| 红海绕行：苏伊士 | 2023-11 → 2024-02 | 76.6 → 42.4（-45%） |
| 红海绕行：曼德 | 2023-11 → 2024-02 | 77.3 → 34.9（-55%） |
| 红海绕行：好望角 | 2023-11 → 2024-02 | 49.3 → 85.8（+74%） |
| 巴拿马干旱限航 | 2023-01 → 2024-01 | 32.7 → 19.5（-40%） |

四个事件方向全部成立、三点联动一致。霍尔木兹 AIS 盲区标注待线上
观察期验证。

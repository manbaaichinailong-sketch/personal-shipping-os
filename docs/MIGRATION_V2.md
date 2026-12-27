# Personal Shipping OS V2 Migration

本分支不直接替换现有 `src/server.ts` / `wrangler.jsonc`，避免未经验证就影响当前 Worker。

## 目标

把 MCP 主链从旧的：

```text
预设三个职业方向
→ 行业 + 招聘 + Personal Fit 统一加权
→ 排名
```

迁移为：

```text
Evidence
→ Canonical Metrics
→ Segment Cycle Blocks
→ Cycle Position
→ Opportunity / Role Family
→ Recruitment Validation
→ Personal Fit
```

---

## Step 1 — 安装 Segment Cycle Engine V0.2

V0.2 当前依赖：

```text
canonical_metric_layer_v01.sql
segment_cycle_engine_v011_patch.sql
segment_cycle_engine_v02.sql
```

远程 D1 执行：

```powershell
npx wrangler d1 execute shipping-career-history --remote --file=segment_cycle_engine_v02.sql
```

验证：

```powershell
npx wrangler d1 execute shipping-career-history --remote --command="SELECT * FROM v_segment_cycle_summary_v02;"
```

当前 evidence set 的回归预期仅用于检查代码是否正常，不是硬编码结论：

```text
Dry Bulk  -> likely TIGHTENING / MEDIUM
Container -> likely MIXED / MEDIUM_HIGH
```

如果数据变化，状态机必须允许输出不同结果。

---

## Step 2 — 独立测试 V2 MCP

### 本地开发配置

```text
wrangler.v2.jsonc
```

启动：

```powershell
npx wrangler dev --config wrangler.v2.jsonc
```

该配置使用远程 D1 binding。2026-08-19 实测中，本地 Worker 已能建立 remote binding，但 Miniflare → remote D1 代理层出现 `D1_ERROR: Failed to parse body as JSON`。该问题不作为 Cycle Engine / MCP 业务逻辑失败处理，而是改用独立云端 Alpha Worker 做端到端验证。

### 云端 Alpha 验证配置

```text
wrangler.v2.deploy.jsonc
```

部署：

```powershell
npx wrangler deploy --config wrangler.v2.deploy.jsonc
```

当前独立测试 Worker：

```text
personal-shipping-os-v2-alpha
https://personal-shipping-os-v2-alpha.manba-shipping.workers.dev
```

该 Worker 与正式 V1 入口隔离，直接绑定现有 `shipping-career-history` D1。

不要先修改正式 `wrangler.jsonc`。

---

## Step 3 — 测试工具

核心回归工具：

```text
get_system_status
get_cycle_metric_quality
get_segment_cycle_state
get_segment_cycle_evidence
validate_recruitment_market
```

### 预期行为

`get_segment_cycle_state`：

- 优先读取 `v_segment_cycle_summary_v02`
- V0.2 不存在时回退 `v_segment_cycle_summary_v01`
- 两者都不存在时返回错误，而不是补造状态

`validate_recruitment_market`：

- 必须先传入上游已生成的 `target_track`
- 不使用 `personal_fit_score` 作为上游筛选条件
- `personal_fit_score` 只作为最终进入性上下文返回

---

## Step 4 — 2026-08-19 V2 Alpha 验收结果

### 1. `get_system_status` — PASS

云端返回：

```text
active_cycle_summary_view = v_segment_cycle_summary_v02
cycle_engine_status = V0.2 available
```

核心 Evidence / Canonical / Cycle / Recruitment 表与视图均可被云端 MCP 识别。

### 2. `get_segment_cycle_state` — PASS

当前回归结果：

```text
Dry Bulk        TIGHTENING / MEDIUM
Container       MIXED / MEDIUM_HIGH
Crude Tanker    UNKNOWN / LOW
Product Tanker  UNKNOWN / LOW
LNG Carrier     UNKNOWN / LOW
LPG             UNKNOWN / LOW
```

Dry Bulk 的 `MEDIUM` 置信度保持受 scenario 证据限制；Container 的 `MIXED` 来自 Demand / Nominal Supply / Effective Supply block 冲突，而不是 evidence count。

### 3. `get_segment_cycle_evidence` — PASS

Dry Bulk 实测返回 15 条 evidence。Observed / scenario、source tier、freshness、basis、canonical role 均保留。

特别保留：

```text
orderbook_to_fleet_ratio = 11.0%  (vessel-count basis)
orderbook_to_fleet_ratio = 13.4%  (source-defined ratio; denominator unclear)
```

两者未被错误平均。

### 4. `get_cycle_metric_quality` — PASS

质量摘要正常返回。Basis conflicts 正确识别：

```text
Dry Bulk / orderbook_to_fleet_ratio / basis_count = 2
Crude Tanker / orderbook_to_fleet_ratio / basis_count = 2
```

Gas 的 stale / effective-supply 缺口、Tanker 的 demand / effective-supply 缺口均被保留，不因 evidence 数量多而自动升级周期结论。

### 5. `validate_recruitment_market` — PASS

用真实 WHUT `target_track = 航运运营/经营`、`job_nature = shore_based` 回归：

```text
job_count = 12
employer_count = 6
school_platform_listed_count = 12
on_campus_verified_count = 0
salary_sample_count = 12
avg_salary_midpoint = 11624.5
```

`personal_fit_score` 只随结果返回，没有参与上游筛选或 Opportunity 生成。

Windows PowerShell 5.1 对 UTF-8 中文请求/响应存在乱码表现；显式发送 UTF-8 body 后数据库可正确命中 12 条记录。该问题记录为客户端显示/编码问题，不视为 MCP / D1 招聘查询逻辑失败。

### 验收结论

```text
Personal Shipping OS V2 Alpha core acceptance: PASS
```

已验证链路：

```text
GitHub V2 branch
→ Cloudflare V2 Alpha Worker
→ Remote D1
→ Canonical Metric Layer
→ Segment Cycle Engine V0.2
→ MCP Cycle / Evidence / Quality / Recruitment tools
```

本次验收仅证明核心技术链路和当前规则能按设计运行，不证明周期预测准确率或职业建议已形成完整闭环。

---

## Step 5 — 正式切换前仍需保留的边界

V2 Alpha 核心回归已通过，但当前 **不自动切换 main / 正式 Worker**。

后续战略缺口仍包括：

```text
Segment Cycle
→ Opportunity Node / Dividend Transmission
→ Role Family
→ Recruitment Validation
→ Personal Accessibility / Fit
→ Final Decision
```

还需要真实岗位回测、招聘连续采集和结果反馈，才能提升职业决策价值。

正式切换时才考虑：

```text
src/server_v221.ts -> 正式主服务（现役入口，见 Step 6）
wrangler.v221.deploy.jsonc -> 合并进正式 wrangler.jsonc
```

旧 `score_three_career_paths` / `demo_score` / 老 `analyze_dry_bulk_cycle` 建议先标为 Legacy，再决定是否删除。

不要在同一轮同时：

- 重写 Cycle Engine；
- 删除旧工具；
- 改正式 Worker 入口；
- 重构全部招聘脚本。

分步迁移更容易定位回归问题。

---

## Step 6 — 2026-12-27 合并前收尾（Muse 审查后）

PR #2（周期输入边界护栏）已合并进 V2 分支。PR #1 合入 `main` 只确立代码基线，**不自动切换线上 Worker**。

现役入口与配置：

```text
现役入口   src/server_v221.ts（2.2.1-alpha，6 个工具，含 JD-aware validator）
legacy     src/server_v2.ts / src/server_v21.ts / src/server_v22.ts（只作历史对照）
V1 入口    src/server.ts（wrangler.jsonc，含工作日 CDFI cron，npm run deploy 部署它）
开发配置   wrangler.v221.jsonc（remote D1 binding）
Alpha 配置 wrangler.v221.deploy.jsonc（无 remote；本次收尾新增，尚未用它部署）
legacy 配置 wrangler.v2.jsonc / wrangler.v2.deploy.jsonc（指向 v22，不要再部署）
```

已验证（2026-12-27）：V2 新文件 tsc strict 0 错误；离线周期护栏测试 7/7；密钥扫描干净。V1 `src/server.ts` 有 7 处既有类型错误（不在 V2 变更内）。

正式切换前必须完成（未完成前不要把 v221 设为正式入口）：

- [ ] MCP `/mcp` 端点加鉴权（当前无任何身份校验，Alpha URL 已写在本文档中）
- [ ] D1 测试副本安装 `segment_cycle_engine_v02.sql` 视图并冒烟 `recommend_roles`
- [ ] 锁定 `agents` 依赖版本（package.json 当前为 `*`）
- [ ] 决定 CDFI 工作日 cron 去留（v221 入口目前只有 fetch，无 scheduled）
- [ ] 决定正式 Worker 名称与 `wrangler.jsonc` 的最终形态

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

V2 测试配置：

```text
wrangler.v2.jsonc
```

启动：

```powershell
npx wrangler dev --config wrangler.v2.jsonc
```

不要先修改正式 `wrangler.jsonc`。

---

## Step 3 — 测试工具

优先测试：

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

## Step 4 — 回归检查

至少检查：

1. Dry Bulk 的 `demand_state / nominal_supply_state / effective_supply_state` 是否符合当前证据；
2. Container 的 `MIXED` 是否来自真实 block 冲突，而不是 evidence count；
3. basis conflict 仍保留 11% vs 13.4% 等不同口径；
4. Tanker / Gas 在证据不足时继续 `UNKNOWN`；
5. 招聘验证不再因为 Personal Fit 高而把某岗位升级成行业机会。

---

## Step 5 — 正式切换

只有 V2 MCP 本地/预览测试通过后，才考虑：

```text
src/server_v2.ts -> 正式主服务
wrangler.v2.jsonc -> 合并进正式 wrangler.jsonc
```

旧 `score_three_career_paths` / `demo_score` / 老 `analyze_dry_bulk_cycle` 建议先标为 Legacy，再决定是否删除。

不要在同一轮同时：

- 重写 Cycle Engine；
- 删除旧工具；
- 改正式 Worker 入口；
- 重构全部招聘脚本。

分步迁移更容易定位回归问题。
# ChatGPT / MCP 推荐使用方式

Personal Shipping OS 的默认使用顺序应保持因果链，不从预设岗位评分开始。

## 1. 先检查数据质量

推荐：

> 先读取各航运分市场的 evidence coverage、canonical metrics、stale/forecast/scenario 数量和 basis conflicts。缺少关键数据时不要补造周期结论。

重点检查：

```text
Demand
Nominal Supply
Effective Supply
Market Confirmation
```

以及：

```text
Orderbook
Fleet growth
Deliveries
Demolition
Ton-mile / ship demand
Effective capacity
Freight / charter market confirmation
```

## 2. 再判断分市场周期

推荐：

> 分别判断 Dry Bulk 与 Container 当前的 cycle position。明确输出事实、block state、cycle position、confidence、position basis、unknowns 和可能导致状态变化的 triggers。

不要：

- 用 BDI 代替整个航运行业周期；
- 把 forecast / scenario 当 observed；
- 把不同 DWT / TEU / CGT / vessel-count basis 的 Orderbook/Fleet 强行比较；
- 因为证据不足仍强行输出“上行”或“下行”。

## 3. 用历史机制推演下一阶段

推荐：

> 在周期位置确定后，再结合历史机制判断未来 3–5 年可能出现的供需转移：需求领先供给、订单扩张、交付滞后、过剩、拆船/延迟交付、有效运力冲击等。给基准/乐观/悲观情景，并写清失效条件。

历史只用于提出机制，不机械套用年份。

## 4. 生成 Opportunity Nodes / Role Families

推荐：

> 根据周期和前瞻机制，先生成最可能受益或获得更多决策权/资源配置权的岗位族。不要读取个人偏好后反向证明岗位有红利。

例如输出形式：

```text
Opportunity Node
→ 价值为什么上升
→ 对应 Role Family
→ 周期敏感度
→ 3–5 年持续性
→ 失效条件
```

## 5. 最后用招聘市场验证

推荐：

> 只对上一步生成的岗位族查询 WHUT 招聘数据库，验证真实岗位数量、公司、城市、薪资、学历门槛、校招平台和官方双选会证据。

招聘数据的作用是：

```text
验证机会是否真正转化为招聘需求
```

而不是：

```text
因为某岗位现在很多 → 所以它长期一定值得进入
```

## 6. Personal Fit 放在最后

推荐：

> 在岗位基本面和招聘市场验证完成后，再分析 Personal Fit、进入难度、英语、成绩、实习、项目、城市和平台偏好。必须保留“岗位好但难进”和“容易进但岗位一般”的区别。

---

# Legacy 工具

以下早期接口只保留兼容/测试价值，不应作为最终职业决策依据：

```text
score_three_career_paths
demo_score
```

原因：它们将行业指标、招聘指标和 `user_skill_match` 放进一个统一加权评分，因果顺序与当前 Personal Shipping OS 不一致。

旧版 `analyze_dry_bulk_cycle` 也应谨慎使用：如果它报告缺少 Orderbook / deliveries / demolition，而 Cycle Evidence DB 已经有这些数据，则优先以新的 Evidence → Canonical → Segment Cycle Engine 链为准。

---

# 推荐的一次完整请求

> 使用 Personal Shipping OS。先检查 Dry Bulk 与 Container 的 evidence quality 和 basis conflicts；再通过 Segment Cycle Engine 判断当前周期位置和置信度；随后依据历史供需转移机制构建未来 3–5 年基准/乐观/悲观情景；从周期与情景生成 Opportunity Nodes 和 Role Families；最后才查询 WHUT 招聘数据验证真实岗位与企业，并在最末层分析 Personal Fit。全过程区分事实、推断、scenario 和 unknown，不允许个人偏好反向决定周期结论。
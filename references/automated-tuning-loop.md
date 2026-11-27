# 受约束的自动调优闭环

适用于候选较多、单次测试昂贵或需要多轮推理的 Tune 任务。普通单变量实验不必引入完整控制器。

## 角色分离

- **Contract**：冻结目标、搜索空间、预算、门禁和停止规则；
- **Proposer**：基于 profile、历史证据和当前 ledger 提出候选及假设；
- **Harness**：渲染最终配置，执行分层测试，提取指标并归档原始证据；
- **Judge**：按 contract 确定性地产生 verdict 和失败归因；
- **Ledger**：保存候选 identity、父子关系、run-id、状态和证据；
- **Promoter**：在独立复验中决定是否替换 baseline。

同一实现可以承担多个机械角色，但 proposer 不能修改指标、门禁或自己的 verdict。

## 候选循环

```text
calibrate baseline/noise
seed from conditional experience + current profile + legal random points
repeat until stop rule:
  propose one minimal change or explicit bundle
  normalize identity and deduplicate
  render and preflight within authorization boundary
  run the cheapest sufficient fidelity
  judge PASS / FAIL / INCONCLUSIVE
  attribute failure and update ledger
  promote only promising valid candidates to higher fidelity
independently re-run fresh baseline and finalists
keep baseline unless a finalist passes promotion
```

## 选择下一候选

优先选择能最大化信息增益或解除当前不确定性的候选，而不是总追逐最高单次分数。结合：当前瓶颈、可行边界、失败类别、候选距离、预计成本和证据强度。对未证实的模型建议视为 hypothesis；对经验建议先做环境匹配。

若候选因资源不足失败，记录边界并探索相邻可行点或显式配套 bundle。若是 harness/基础设施故障，不更新候选优劣排序。修复测量链后生成新 run-id。

## 防止局部最优和错误累积

- 使用多起点，保留少量探索预算给与当前最佳方案结构不同的候选；
- 定期做反证探针，例如临时关闭被认为有效的层，验证收益是否真实；
- patch stacking 必须保留父候选与逐层证据；无法单独归因时标记 bundle；
- 当前 anchor/profile 与历史经验冲突时，当前测量优先；
- 任何自动摘要必须回链原始 run，不把解释写成观测事实。

## 停止与回退

达到预算、连续无进展、候选重复、噪声无法收敛、风险超限或用户停止时结束。结束不等于成功：只有独立复验为 PASS 的候选可替换 baseline；否则保留 baseline，并输出已知边界、失败分布和下一次最有价值的实验。

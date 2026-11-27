# 实验契约

自动或多轮调优开始前，用机器可读 contract 固定“优化什么、允许改什么、如何判定、何时停止”。推荐从 `templates/campaign.yaml` 复制，并为每次语义修改生成新的 revision。

## 必需内容

- **objective**：主目标、方向、单位，以及不可被主目标抵消的 guardrails；
- **frozen identities**：运行时、部署、配置、负载和验收身份；
- **mutable surface**：允许修改的参数、范围、依赖关系和合法组合；
- **patch boundary**：是否允许代码变更、允许路径、构建与回滚要求；
- **budget**：总时长、GPU 时间、最大候选数和连续无进展上限；
- **fidelity ladder**：各阶段的时长、重复、工作负载覆盖与正确性强度；
- **verdict policy**：PASS/FAIL/INCONCLUSIVE 的门禁与失败归因；
- **promotion**：新鲜 baseline、配对顺序、噪声估计和最终确认条件；
- **stop rules**：预算耗尽、无进展、重复候选、风险或人工停止条件。

## 变更规则

执行中不得静默改变 objective、负载、SLO、正确性、指标实现或硬件范围。若确需修改：

1. 关闭当前 revision 或标记暂停；
2. 记录原因和影响字段；
3. 创建新 revision；
4. 明确旧 run 是否可复用、仅作先验或完全不可比；
5. 重新运行受影响的 correctness 与 anchor。

运行时发现的实际 argv、镜像 digest 或模型 revision 与 contract 不一致时，先判测量链 `INCONCLUSIVE`，不要自动改 contract 来“匹配现场”。

## 授权边界

contract 描述技术搜索空间，不授予额外权限。启动服务、占用 GPU、远端写入、打补丁、编译、安装或停止进程仍需遵守用户明确授权。参数搜索和代码补丁是两个独立授权面。

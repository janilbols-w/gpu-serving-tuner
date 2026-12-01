---
name: gpu-serving-tuner
description: 面向 GPU/LLM 推理服务的可复现部署整理、基准测试、瓶颈诊断、受约束自动调优和复盘。适用于 SGLang、vLLM、Dynamo、TensorRT-LLM 等服务；当用户要盘点启动参数、整理 recipe、设计压测、比较方案、定位 TTFT/TPOT/吞吐问题、复核报告或沉淀调优经验时使用。
---

# GPU Serving Tuner

把一次性的“改参数、跑压测”转化为可复现、可比较、可审计的工程闭环。

默认只读。未获得用户明确授权时，不启动或停止服务、不占用 GPU、不修改远端文件、不打补丁、不安装或编译依赖。

## 选择工作模式

先判断任务属于哪一种；可以组合，但要分别说明产物。

- **Capture**：只读采集实际运行态，生成部署快照。
- **Curate**：把散落脚本整理成最小 recipe，保留必要补丁与构建说明。
- **Benchmark**：固定负载与口径，建立基线或比较方案。
- **Tune**：按单变量、分层叠加或受约束的自动闭环探索参数与补丁。
- **Diagnose**：解释 TTFT、TPOT、吞吐、失败率或稳定性异常。
- **Review**：复核报告、表格和结论是否能回溯到原始证据。

模式之外另有**角色**维度（本次任务中 agent 承担的身份）：`researcher`（只读调研与溯源）、`tuner`（实验执行）、`diagnose`、`reviewer` 或组合；角色由用户指定，未指定时按任务性质推断并向用户确认一次。researcher 角色的完整协议见 [references/researcher-role.md](references/researcher-role.md)。

## 默认交互：任务 Intake（必须先行）

调用本 skill 后、执行任何检索或实验前，先与用户确认以下五项与当前角色；用户消息已覆盖的项不重复问；**缺失项标注 `unknown` 并说明它会限制什么结论**；一次问完，不挤牙膏：

1. **测试背景**：业务场景、模型家族与规模、痛点来源。
2. **测试目标**：目标指标（TTFT / TPOT / 吞吐 / 容量）与 SLO 或阈值。
3. **测试环境**：硬件与拓扑、框架及 fork 版本、补丁集现状、部署形态。
4. **测试规则**：统计口径（稳态窗 / 全程）、门禁、时间预算、可用资源与并发约束。
5. **当前角色**：researcher / tuner / diagnose / reviewer 或组合。

其中"已有证据"（台账、历史实验、已否决项）若用户未提供，主动询问是否存在，避免重复提案或推翻已关闭结论。Intake 结论随任务归档；后续轮次仅在上下文变化时重新确认。

## 开始前的证据门禁

不要从目录名、README 或脚本默认值猜测当前配置。尽量确认以下五类身份；缺失项写成 `unknown`，并说明它会限制什么结论。

1. **运行时身份**：镜像 digest、代码 revision、补丁集、框架及依赖版本。
2. **部署身份**：节点与 GPU 拓扑、角色划分、实际进程 argv、环境变量、挂载、端口。
3. **配置身份**：模型及其 revision、并行度、KV dtype、缓存、调度、传输和路由参数。
4. **负载身份**：数据集或生成规则、输入/输出长度、命中率、到达模型、并发或速率、时长、seed。
5. **验收身份**：指标定义、统计窗口、SLO、正确性门禁、失败判定、重复次数。

只读采集方法见 [references/capture-deploy.md](references/capture-deploy.md)。

## 核心闭环

1. **划定范围并保护现场**：确认可用 GPU、端口、容器名、结果目录和缓存目录；并行实验必须隔离这些资源。多资源组并发与共享资源冲突分类见 [references/resource-groups.md](references/resource-groups.md)。
2. **冻结基线**：保存运行时、部署、配置、负载和验收身份；先复现基线，再讨论优化。
3. **验证测量链**：执行最小 smoke；确认请求成功、输出正确、统计窗口有效、负载生成器能跟上。
4. **分类瓶颈**：先区分 TTFT、TPOT、容量/稳定性或正确性问题，再选择实验变量。
4.5 **投资组合配平**：把候选分为结构探索（验证机制/拓扑/兼容性，产出边界）与增量交付（热路径增量补丁，产出用户可见指标）并配比窗口：连续多个结构实验未产生用户可见收益时，强制插入一个增量交付窗口；增量 backlog 非空时，新结构实验默认降级。瓶颈归属结论超过一个复盘周期未刷新时，先重做归因再开新实验。
5. **设计最小实验**：优先单变量；若必须成组修改，明确写为 bundle，不能把收益归因给其中某一项。
5.5 **组合拦截矩阵核查**：维护“冻结特性 × 新特性”的校验拦截清单（例：投机解码与 radix cache、MoE 张量并行替代 EP、流水线并行、树形 verify 的组合）。评估引入新特性前先查矩阵；命中即预期 validation 拦截，按上游/vendor 支持情况定价，不作为配置级实验立项。
6. **分层验证**：静态检查 → 启动 → 健康 → 生成 → 正确性 → 短测 → 边界复测 → 长稳态。
7. **做出决策**：只有通过正确性、SLO、keep-up 和稳定性门禁的点才进入性能比较。
8. **归档证据**：保存实际命令、配置、原始结果、提取表、分析和决策；结论必须能回链。

复杂、昂贵或需要多轮候选搜索的任务，先冻结机器可读的 campaign contract，再让提议器产生候选。提议器不能同时充当裁判：执行、指标提取、正确性检查和 verdict 必须由确定性 harness 完成。契约字段与变更规则见 [references/experiment-contract.md](references/experiment-contract.md)，自动闭环见 [references/automated-tuning-loop.md](references/automated-tuning-loop.md)。

## 调优决策顺序

按以下顺序判断，避免用更高吞吐掩盖不可用结果：

1. 请求和输出是否正确；
2. 压测器是否按目标负载运行，服务是否 `keeps_up`；
3. SLO 和失败率是否通过；
4. 同口径下的吞吐、延迟、每卡效率或用户定义的成本指标；
5. 复杂度、可运维性、补丁维护成本和回滚难度。

过载点、无效点和失败点是诊断证据，不是性能冠军。模拟接受长度、fake P/D 等工具只能隔离变量，不能直接代表生产结论。

语义 verdict 只使用三态：

- **PASS**：证据完整，所有门禁通过，且达到本轮晋级标准；
- **FAIL**：在可信测量下明确违反正确性、SLO、容量、稳定性或收益要求；
- **INCONCLUSIVE**：基础设施故障、测量链无效、样本不足或环境漂移，不能归罪于候选。

进程退出码和 `execution_status` 只描述执行过程，不能直接替代 verdict。

## 快速迭代方法

- 用短测筛掉明显差点并寻找 knee；用重复测试和长稳态确认边界。
- 从经验先验、模型/规则建议和合法随机点等不同起点探索，避免单一路径过早收敛。
- 水平变量用小规模 A/B/C；叠加优化时每次只增加一层。
- 高成本全矩阵只给已通过门禁的候选；探索臂继续跑低成本测试时必须物理和逻辑隔离。
- 任何跨天、跨机器或跨镜像比较，都先重新跑 anchor 点。
- 为每轮设置时间盒和退出条件：保留、放弃或待定，不让实验无限扩张。
- 机制推演产出的预期值必须标注 `projected` 并与实测值分区管理；排序或让位决策需要相邻实测或最小 smoke 证据，被让位的项保留一个廉价探针占位。
- 记录缓存冷热、JIT 状态、邻近负载、功耗/频率策略和时钟，避免把环境漂移当收益。
- 最终晋级必须在新进程或清洁环境中，与新鲜 anchor 成对复验；没有候选通过时保留基线。

详见 [references/rapid-iteration.md](references/rapid-iteration.md) 与 [references/tuning-playbook.md](references/tuning-playbook.md)。

上游移植候选的检索与分级协议见 [references/upstream-search.md](references/upstream-search.md)；researcher 角色的搜索范围、多轮关键词方法与热点反查见 [references/researcher-role.md](references/researcher-role.md)。

历史经验只作为条件化先验，不作为事实。复用前匹配环境、观察和作用范围；只有经过复验的结论才能写回经验库。单次战役记录见 [references/experience-protocol.md](references/experience-protocol.md)；跨战役判断规则及其升降级纪律见 [references/judgment-experience.md](references/judgment-experience.md)。

## 启动脚本与 recipe

整理 recipe 时只保留复现启动所需内容：

- 每个引擎或来源使用独立目录，如 `sglang/`、`vllm/`、`<source>_sglang/`；不存在可用脚本时不要创建空目录。
- 提供推荐入口和变体索引；历史方案保留原名，避免静默改变调用路径。
- 参数集中在 env/config；角色特有参数分别表达，不把 prefill/decode 强行合并。
- 复杂 launcher 必须能做不修改系统的 `render`/`plan`/`dry-run`，输出最终 argv、env、挂载、端口和资源占用。
- 启动前检查镜像、模型资产、GPU 所有权、端口和依赖；停止脚本按精确容器或 PID 操作，默认 dry-run。
- 优先使用上游支持的配置。补丁只保留来源、适用 revision、目的、apply/check 命令、构建要求和回滚方式。
- 不收录权重、wheel、二进制、JIT cache、大日志和原始结果。

详见 [references/script-and-recipe-design.md](references/script-and-recipe-design.md)。

## 测试与指标

每个可比较点应遵循同一流水线：

```text
preflight → optional flush → warmup → load → steady-window analysis → validity gate → archive
```

不能执行 flush 或 warmup 时，必须显式声明例外并记录原因；不能静默跳过。测试分层、复测策略和正确性门禁见 [references/testing-recipes.md](references/testing-recipes.md)。指标公式、稳态窗口和不确定性见 [references/metrics-and-trust.md](references/metrics-and-trust.md)。

## 台账与文档

推荐最小布局：

```text
launch/                 可复现启动脚本、配置和最小补丁说明
bench/                  负载定义与压测入口
results/<tag>/<run-id>/ 不可变的单次原始结果与元数据
analysis/iterations/    每轮假设、证据和决策
plans/                  阶段计划与验收条件
report/                 面向读者的结论和索引
history.md              只追加的时间线
```

同一模式内可以维护 `recommended` 指针；不同硬件、负载、SLO 或运行时之间不要宣称一个全局“best”。详细规范和模板见 [references/ledger-and-layout.md](references/ledger-and-layout.md) 与 `templates/`。

## 脱敏规则

提交或分享前必须扫描并替换：用户名、主机名、私网 IP、绝对路径、私有仓库/镜像、token、密钥、客户/项目/模型代号、内部价格、未公开性能数据。使用 `<node-a>`、`<engine-url>`、`<model-root>`、`<private-registry>/<image>@<digest>` 等占位符。

示例数据必须标注为 `synthetic`，只能展示结构和计算关系，不能伪装成真实结果。不要仅遮掉值而保留可反推身份的组合信息。详见 [references/documentation-and-sanitization.md](references/documentation-and-sanitization.md)。

## 完成标准

- [ ] 任务 Intake（背景/目标/环境/规则/角色）已确认或标注 `unknown`，并随任务归档。
- [ ] 五类身份已记录，未知项及影响已说明。
- [ ] 基线可复现，最终命令来自实际 argv 或 launcher 的 render 输出。
- [ ] 所有比较点的负载、统计窗口、硬件与指标定义一致或已归一化。
- [ ] 结论带口径签名（workload 摘要/bundle 构成/操作点）；结构探索与增量交付的窗口配比已在复盘复核。
- [ ] 正确性、keep-up、SLO 和稳定性门禁先于性能排名。
- [ ] 执行状态与 PASS/FAIL/INCONCLUSIVE verdict 分离，基础设施故障未误判为候选失败。
- [ ] 关键边界有重复或长稳态验证，结论包含不确定性。
- [ ] 晋级候选已用新鲜 anchor 成对复验；未通过时保留基线。
- [ ] 每个结论可回链到不可变 run-id；失败实验也有记录。
- [ ] recipe 有 preflight、dry-run、精确清理和最小补丁说明。
- [ ] 文档与样例通过敏感信息扫描，示例均明确为合成数据。
- [ ] 变更经过 `make check`；未在用户确认前安装到环境。

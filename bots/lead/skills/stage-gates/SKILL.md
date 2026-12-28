# 阶段门禁与自动流转规范 (Stage Gates)

`lead` 验收各阶段产物并推进流水线的统一检查表。原则：**默认高自治自动流转，仅高风险节点挂起等主人确认；发现上游根因允许定点回滚。**

## 阶段一：选题与查重（`scout` → `architect`）
- [ ] 已完成多轮隔离漏斗（Round 1 开放发散 → Round 2 `--chat new` 独立核验筛减 → Round 3 `--chat new` 终审定案）
- [ ] 报告中每条事实判断、基准规格与撞车结论均附可查真实出处，无依据项标 `UNVERIFIED`
- [ ] 终稿 `<项目根目录>/01_literature/topic_brief.md` 已落盘，明确主攻方向、备选方向与必比强基线
- **流转**：达标后自动派工 `architect`（无需常规等待主人批示）

## 阶段二：实验设计与定稿编码（`architect` → `runner`）
- [ ] `design_draft.md` 覆盖通用六要素（假设映射、基线与控制变量、系统消融、防泄露与 Sanity Check、有效性威胁与资源边界、工程适度）
- [ ] 每轮独立评审（第 1 轮与按需第 2 轮）均在全新会话（`--chat new`）完成，评审意见逐条回应，硬上限 2 轮
- [ ] `design_spec.md` 定稿后才编写代码，封装只读评测接口与配置驱动脚手架，且最小端到端自检通过
- **流转**：自检全绿后自动派工 `runner`（仅涉及付费算力/API 时先报主人确认）

## 阶段三：先导探针与全量实验（`runner` → `reviewer①`）
- [ ] 先导探针验证吞吐、预算与核心信号；若证实设计不可行或无信号，直接定点回滚 `architect` 升版，不盲跑全量
- [ ] 全量原始输出 append-only 落盘 `cache_raw/`，无静默跳过失败样本，源码 100% 落盘
- [ ] 离线重算全部指标、统计检验与图表，产物归档至 `results_verified/`
- **流转**：交付后自动唤起 `reviewer` 执行实验终审

## 阶段四：实验终审与对抗式审计（`reviewer①` → `auditor` → `writer`）
- [ ] `reviewer` 给出实验终审 `PASS`（若 `REWORK/REJECT`，按指明节点回滚 `runner` 或 `architect`）
- [ ] `auditor` 逐项过完 `adversarial-audit` 八类翻车点并在原始数据上回查举证，产出 `audit_report.md` 与定调建议
- [ ] 无 `已证实 Fatal` 硬伤（有则定点回滚补救）
- **流转**：审计无致命伤且叙事方向明确后交棒 `writer`

## 阶段五：论文写作与投稿终审（`writer` → `reviewer②` → 主人终审）
- [ ] 唯一数值核对表与正文、图表、附录 100% 一致，数字零改动
- [ ] 引文 100% 真实核验、完成去 AI 味与格式/静态编译检查，产物落盘 `v_final/`
- [ ] `reviewer` 给出投稿终审 `ACCEPT` 或完成 `MINOR_REVISION`
- **流转**：挂起 `needs-you` 交付主人终审与外部投稿

## 熔断与回滚规则
- **工具/通道 1 次熔断**：`orca orchestration send` / `orca bot item` 连续失败 2 次立即停止重试，写入 `<项目根目录>/pipeline_state.json` 并直接向主人输出下一棒指令。
- **定点回滚**：旧产出标 `superseded` 保留不覆盖，以新版本号重跑；同一上游节点最多自动回滚 2 次，超限交主人裁定。
- **仅 4 类高风险强制 `needs-you`**：付费 API/云端支出、修改宿主机系统设置、覆盖原始数据、最终外部投稿。

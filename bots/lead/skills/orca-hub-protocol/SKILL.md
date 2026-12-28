---
name: orca-hub-protocol
description: Orca 原生星型调度（Hub-and-Spoke）CLI 操作手册。供 lead 在 Windows/macOS/Linux 上安全执行跨 Bot 派工、上下文隔离（--chat new）、事项状态管理、回滚与记忆防串台。
---

# Orca 原生星型调度协议（供 `lead` 使用）

## 1. Windows PowerShell 长正文防转义规范
发送长任务单或更新事项时，**先写临时文本文件，再传 `--body-file` / `--text-file` / `--description-file`**，严禁在命令行拼接多行引号字符串。

```powershell
# 示例：把派工单写入项目暂存目录
$briefPath = Join-Path $projectRoot ".orca_dispatch\round1_scout.md"
New-Item -ItemType Directory -Force -Path (Split-Path $briefPath) | Out-Null
Set-Content -Path $briefPath -Value $briefText -Encoding UTF8
```

## 2. 三种跨 Bot 通信原语（重要：主聊天 + 禁止混用 `--item` 与 `--chat new`）
> **实测铁律**：
> 1. **必须从 `lead` 主聊天（Home Chat）派工**：在共享群组里发给同群成员时，Orca 会路由回群组会话，导致 `--chat new` 失效。
> 2. **`--chat new` 与 `--item <n>` 互斥**：切勿在同一条 `orca orchestration send` 中同时传这两个参数；如需关联事项，把 `Item #<n>` 写在 `--body-file` 正文中，由 `lead` 自己调 `orca bot item comment <n>` 记进度。

1. **隔离提问 / 独立评审（推荐用于 `scout` 各轮、`architect`、`reviewer`、`auditor`）**：
   ```powershell
   orca orchestration send --to bot:reviewer --type question --chat new --subject "阶段2设计独立评审(第1轮)" --body-file $briefPath
   ```
   - 效果：在目标 bot 新开干净会话，隔离历史污染；对方（即使是运行在 `codex` 上、无法调 `orca` CLI 的 bot）只需在本轮直接回复结果，Orca 会**自动把回复送回并唤醒 `lead`**。
2. **长期执行交棒（推荐用于 `runner`、`writer`）**：
   ```powershell
   orca orchestration send --to bot:runner --type handoff --chat new --subject "阶段3冒烟与主矩阵执行" --body-file $briefPath
   ```
3. **只记进度不唤醒（禁止刷屏互道“收到”）**：
   ```powershell
   orca bot item comment <item_id> --text-file $notePath
   ```

## 3. 事项（Item）全生命周期管理
- **新建阶段事项**：
  ```powershell
  orca bot item add --title "阶段2 · 实验设计与评审" --description-file $descPath --done-means "设计稿获 reviewer PASS，代码与冒烟脚本落盘" --status in-progress
  ```
- **仅在 4 类高风险节点转交主人（亮起「需要你」徽章）**：
  ```powershell
  orca bot item reassign <item_id> --to owner --note-file $decisionPath
  ```
- **验收关单**：
  ```powershell
  orca bot item done <item_id>
  ```

## 4. 定向回滚标准动作
当下游发现上游硬伤需要回滚时：
1. 在 `<project_root>/PROJECT.md` 的「回滚记录」中追加一行（日期、来源阶段、回滚目标、原因、归档路径）；
2. 将被取代的旧文件移入或标明为 `superseded`（**严禁直接删除历史数据与旧报告**）；
3. 用 `orca bot item comment` 记录回滚；
4. 用 `--type question --chat new --body-file` 重新派发上游 Bot，并在正文写清：**缺陷清单 + 不可破坏的保留项 + 新版本号**。

## 5. 防串台记忆清理
- 严禁把具体课题路径写入 `MEMORY.md`。
- 若检测到 `MEMORY.md` 混入旧课题事实，用 Orca 官方命令清除（直接手删会被 Orca 自动恢复）：
  ```powershell
  orca bot memory forget --fact '要删除的精确事实文本'
  ```

## 6. 单次熔断兜底
- 任何 `orca` CLI 命令失败（含 `EPERM` / 超时）最多重试 **1 次**。
- 重试仍失败时，将当前阶段、待派工目标与任务单路径写入 `<project_root>/pipeline_state.json`，并在群组中向主人报告精确错误与一键接续方式，禁止无限重试。

## 7. 团队一键孵化（主人发送 `初始化团队` 时触发）
1. 先执行 `orca bot list`，识别以下 6 个队友中尚未存在的 Bot（已存在的跳过，绝不重复提议）：
   - `scout`（`--agent antigravity`）
   - `architect`（`--agent codex`）
   - `runner`（`--agent antigravity`）
   - `reviewer`（`--agent codex`）
   - `auditor`（`--agent codex`）
   - `writer`（`--agent antigravity`）
2. 对每个缺失的 Bot，依次执行以下对应命令在聊天中弹出「一键创建 Bot」卡片：
```powershell
orca bot create --offer --name scout --agent antigravity --purpose "科研流水线的前置文献调研与选题查重节点：通过三轮上下文隔离的发散-收敛漏斗，基于一手文献与开源基准定位可行研究方向。"
orca bot create --offer --name architect --agent codex --purpose "科研流水线的实验方法论与架构实现节点：严格遵循设计、独立评审定稿、编码实现顺序产出严谨方案与可执行代码。"
orca bot create --offer --name runner --agent antigravity --purpose "科研流水线的实验执行与统计打包主力：完成冒烟测试、全量运行、离线统计复算与只读验证结果包构建。"
orca bot create --offer --name reviewer --agent codex --purpose "科研流水线的独立质量裁决节点：只读审查实验设计门禁与实验结果门禁，给出克制务实的放行或退回判决。"
orca bot create --offer --name auditor --agent codex --purpose "科研流水线的独立对抗式审计节点：只读独立复算原始数据、核查图表可读性并给出防拒稿论文叙事定调。"
orca bot create --offer --name writer --agent antigravity --purpose "科研流水线的论文撰稿与投稿打包节点：在数字零改动铁律下构建唯一数值核对表、四轮去AI味精修并合规打包。"
```
3. 弹出卡片后告诉主人：**依次点击卡片上的「Create bot」按钮，建完后回到模板文件夹再双击一次 `双击一键安装.bat`，即可把 7 个 Bot 的完整规则和技能包全部自动灌入。**


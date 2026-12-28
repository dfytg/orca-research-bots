# Orca Research Bots (v3)

基于 **Orca Desktop** 的星型多智能体科研流水线模板（**Antigravity + Codex** 双智能体自动接力），覆盖「选题查重 → 实验设计与评审 → 执行与统计 → 对抗审计 → 论文成稿打包」全流程，支持任意课题复用与定向回滚。

## 适用范围

- **运行环境**：Orca Desktop（Windows / macOS / Linux），需已配置 **Antigravity + Codex** 双智能体；不强制要求 GPU 或本地 TeX。
- **适用场景**：AI / ML / RL、数据科学、生信与医学统计、社科实证、工程仿真、系统综述，以及湿实验课题的选题、统计设计与论文成稿。
- **输出格式**：英文顶会/顶刊 LaTeX（无本地 TeX 时自动打包 Overleaf 双盲 `.zip`）、Word（`.docx`）与 Markdown。
- **边界说明**：需在 Orca 内运行；内置“数字零改动”与一手引文核验红线，不用于无数据支撑的论文生成。

## 快速开始

> Windows 下载 `.zip` 后若遇安全提示，右键压缩包「属性 → 解除锁定」再解压，或弹窗点「更多信息 → 仍要运行」。

1. **创建核心 Bot**：打开 Orca，点击 `+` 新建名为 **`lead`** 的 Bot，智能体选 **Antigravity**。
2. **首次注入**：
   - Windows：双击 **`双击一键安装.bat`**（自动探测 `.orca\bots`，找不到时可拖入目录）
   - macOS / Linux：运行 `bash install.sh`
3. **一键孵化团队**：在 Orca 对 `lead` 发送 **`初始化团队`**，依次点击弹出的 6 张创建卡片；建完后**再运行一次步骤 2 的安装脚本**灌入完整规则与技能。
4. **拉群启动**：在 Orca 新建群组拉入全部 7 个 Bot，确认底部回复对象为 **`lead`**（或开头写 `@lead`），发送：
   ```text
   @lead 新课题：<研究方向>，项目目录：<空目录绝对路径>，目标期刊/格式：<可选，如 TMLR 英文双盲 LaTeX>
   ```

## Bot 分工

| Bot | 智能体 | 职责 |
| :--- | :--- | :--- |
| `lead` | Antigravity | 星型总调度、事项管理、定向回滚、定时巡检 |
| `scout` | Antigravity | 三轮隔离漏斗调研与一手文献查重 |
| `architect` | Codex | 实验方案设计、响应评审修订、编码实现 |
| `runner` | Antigravity | 冒烟测试、批量执行、离线统计与只读结果包构建 |
| `reviewer` | Codex | 只读门禁裁决（设计门禁 / 结果门禁） |
| `auditor` | Codex | 只读对抗式数据复算、图表核查与论文定调 |
| `writer` | Antigravity | 唯一数值核对表、四轮去 AI 味精修、引文核验与投稿打包 |

## 常用说明

- **已有 7 个 Bot**：直接运行一次安装脚本即可（加 `-SkipWriter` / `--skip-writer` 可保留原有 `writer`）。
- **数据安全与还原**：仅增量更新 `SOUL.md`（自动备份为 `*.bak.<时间戳>`）与模板 `skills/`，不触碰 `bot.json`、`MEMORY.md` 及用户自有技能。
- **`orca` 命令提示未找到**：正常现象；`orca` CLI 由软件自动注入 Bot 内部环境，无需手动配置系统 PATH。

## 协议与免责声明

- **开源协议**：本项目采用 [GNU GPL-3.0](LICENSE) 协议，二次修改与分发须保持同等开源。
- **第三方技能**：`bots/writer/skills/` 保留原作者版权与协议，见 [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)。
- **免责声明**：本工具仅作科研流程辅助，使用者对数据真实性、学术伦理及期刊 AI 披露要求负全部责任；软件按“现状”提供，不保证投稿录用。

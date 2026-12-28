# Orca Research Bots

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20macOS%20%7C%20Linux-lightgrey.svg)](#环境要求)
[![Orca](https://img.shields.io/badge/Runtime-Orca%20Desktop-orange.svg)](https://orca.dev)

一套面向 **[Orca Desktop](https://orca.dev)** 的开源科研多智能体配置模板（共 7 个专职 Bot）。通过 **Antigravity + Codex** 双智能体分工协作，将文献调研、实验设计、独立评审、代码执行、数据审计与论文写作串联为可复用的自动化工作流，减少人工复制粘贴并避免 Windows 沙箱权限冲突。

## 工作流概览

所有跨 Bot 调度与状态流转由 `lead` 统一管理，仅在关键决策节点提醒人工确认：

```text
选题查重 (scout) ─▶ 实验设计与独立评审 (architect ↔ reviewer) ─▶ 执行与统计 (runner) ─▶ 对抗审计 (auditor) ─▶ 论文成稿与打包 (writer)
```

## 环境要求与适用范围

- **运行软件**：[Orca Desktop](https://orca.dev)（支持 Windows 10/11、macOS、Linux）
- **智能体配置**：需在 Orca 中配置 **Antigravity** 与 **Codex**（执行与调度节点使用 Antigravity，设计/评审/审计节点使用 Codex）
- **硬件与工具**：不强制要求独立显卡或本地 LaTeX 环境（支持生成 Overleaf 可编译投稿压缩包或 Word 文档）
- **适用学科**：AI / 机器学习、数据科学、生物信息与医学统计、工程仿真、社科实证及系统综述；湿实验课题亦可用于前期查重、实验统计设计与后期数据分析、绘图和写作

## 快速开始

> **Windows 提示**：从浏览器或聊天软件下载 `.zip` 后，建议先右键压缩包 →「属性」→ 勾选「解除锁定」再解压。

### 1. 创建调度节点
打开 Orca，点击左侧 `+` 新建一个 Bot：名称填 **`lead`**，智能体选择 **Antigravity**。

### 2. 运行安装脚本
- **Windows**：直接双击根目录的 **`双击一键安装.bat`**（若 `.orca\bots` 位于自定义路径，可将目录拖入窗口）
- **macOS / Linux**：
  ```bash
  bash install.sh
  ```

### 3. 初始化其余 Bot
回到 Orca，向 `lead` 发送 **`初始化团队`**，依次确认弹出的 6 张创建卡片；完成后**再次运行第 2 步的安装脚本**，注入全部配置与技能。

### 4. 创建群组并启动课题
在 Orca 新建群组并拉入全部 7 个 Bot，将底部回复对象设为 **`lead`**（或在消息开头写 `@lead`），发送：

```text
@lead 新课题：<研究方向或想法>，项目目录：<空文件夹绝对路径>，目标期刊：<可选，如 TMLR 英文双盲 LaTeX>
```

## 角色分工

| Bot | 智能体 | 核心职责 |
| :--- | :--- | :--- |
| `lead` | Antigravity | 总调度中枢，负责任务派发、进度跟踪、定向回滚与人工决策提醒 |
| `scout` | Antigravity | 三轮隔离文献检索与查重，输出带一手来源的候选方向与排雷表 |
| `architect` | Codex | 编写实验设计方案，经独立评审通过后再进行代码实现 |
| `runner` | Antigravity | 执行冒烟测试、批量实验、离线统计复算并构建只读结果包 |
| `reviewer` | Codex | 只读独立评审，对实验设计与实验结果给出明确放行或修订结论 |
| `auditor` | Codex | 只读对抗式审计，独立复算原始数据、核查图表并制定论文叙事口径 |
| `writer` | Antigravity | 生成唯一数值核对表、多轮去 AI 味精修、核验真实引文并打包投稿文件 |

## 仓库结构

```text
.
├── bots/                     # 7 个 Bot 的 SOUL.md 与配套 skills/
├── PROJECT_TEMPLATE.md       # 单课题上下文清单模板（防止跨课题记忆串台）
├── 双击一键安装.bat            # Windows 一键安装入口
├── install.ps1               # Windows 安装脚本（支持 -DryRun / -SkipWriter）
├── install.sh                # macOS / Linux 安装脚本（支持 --dry-run / --skip-writer）
├── LICENSE                   # GNU GPL-3.0 协议全文
└── THIRD_PARTY_LICENSES.md   # 第三方技能归属与非官方隶属声明
```

## 常见问题

- **已存在同名 Bot**：直接运行安装脚本即可覆盖更新（加 `-SkipWriter` 或 `--skip-writer` 可保留原有 `writer`）。
- **数据安全与回滚**：安装脚本会自动将原有 `SOUL.md` 备份为 `SOUL.md.bak.<时间戳>`，且不修改 `bot.json`、`MEMORY.md`、聊天记录及用户自行安装的其他技能。
- **终端提示找不到 `orca` 命令**：属正常现象，`orca` CLI 仅在 Orca Bot 运行环境内自动注入，无需手动配置系统环境变量。

## 开源协议与免责声明

- **开源协议**：本项目原创的 `SOUL.md`、自研技能与安装脚本采用 **[GNU GPL-3.0](LICENSE)** 协议开源，任何二次修改与分发须保持同等开源，禁止闭源打包售卖。
- **第三方版权与非官方声明**：本项目为独立社区配置模板，**与 Orca、Antigravity、Codex、Overleaf 及任何期刊出版机构均无官方隶属或合作关系**；`bots/writer/skills/` 中随附的第三方开源技能归原作者所有，详见 [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)。
- **免责声明**：本仓库按“现状（AS IS）”提供，不保证论文录用，不对本机执行风险、API/算力费用或第三方服务变动承担责任；使用者对论文数据真实性、引文准确性、涉密数据保护及目标期刊 AI 披露规范负全部责任。

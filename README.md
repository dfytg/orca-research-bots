# Orca Research Bots

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20macOS%20%7C%20Linux-lightgrey.svg)](#环境要求)
[![Orca](https://img.shields.io/badge/Runtime-Orca%20Desktop-orange.svg)](https://orca.dev)

一套跑在 **[Orca Desktop](https://orca.dev)** 里的科研 Bot 配置，包含 7 个分工明确的角色。装好后，查文献、设计实验、评审方案、写代码、跑统计、核对数据到写论文，由 `lead` 在后台自动接力完成，不用手动复制粘贴。

## 工作流程

由 `lead` 统一派活和盯进度，只有遇到关键拍板点才会通知你：

```text
查文献选题 (scout) ─▶ 设计与评审 (architect ↔ reviewer) ─▶ 跑实验算统计 (runner) ─▶ 核查数据与图表 (auditor) ─▶ 写论文打包 (writer)
```

## 环境要求

- **软件**：[Orca Desktop](https://orca.dev)（支持 Windows 10/11、macOS、Linux）
- **账号**：在 Orca 中配置 **Antigravity** 和 **Codex**（跑命令、查资料和调度用 Antigravity；设计、审稿和写代码用 Codex，避开 Windows 下 Codex 调 Orca 命令的权限报错）
- **硬件**：不要求独立显卡，也不要求本机装 LaTeX（论文可直接打包成 Overleaf 压缩包，或转为 Word）
- **适用课题**：AI / 机器学习、数据分析、生信与医学统计、工程仿真、社科实证、文献综述；需要进实验室做湿实验的课题，也可以用它完成查重、统计设计与后期画图写稿

## 安装与使用

> **Windows 提示**：如果压缩包是从浏览器或聊天软件下载的，建议先右键 `.zip` →「属性」→ 勾选「解除锁定」再解压。

### 1. 创建 `lead`
打开 Orca，点击左侧 `+` 新建一个 Bot：名字填 **`lead`**，模型选 **Antigravity**。

### 2. 运行安装脚本
- **Windows**：双击根目录下的 **`双击一键安装.bat`**（若 `.orca\bots` 在自定义路径，把目录直接拖进窗口即可）
- **macOS / Linux**：
  ```bash
  bash install.sh
  ```

### 3. 一键创建其余 6 个 Bot
回到 Orca，在 `lead` 聊天框发送 **`初始化团队`**，依次点完弹出的 6 张创建卡片；建好后**再运行一次第 2 步的安装脚本**，把全部规则和技能写入。

### 4. 在 `lead` 主聊天启动课题
不需要建群——直接留在 Orca 的 **`lead` 主聊天（Home Chat）** 中发一句即可启动（在主聊天里派活，每轮调研和评审才会真正新开独立子对话 `--chat new`，避免上下文互相干扰）：

```text
新课题：<写你的研究想法>，项目目录：<找个空文件夹粘贴路径>，目标期刊：<可选，如 TMLR 英文双盲 LaTeX>
```

## 7 个 Bot 各自做什么

| Bot | 模型 | 负责的工作 |
| :--- | :--- | :--- |
| `lead` | Antigravity | 总管，拆任务、派活、管进度，出错时退回重做，需要拍板时提醒你 |
| `scout` | Antigravity | 查文献、查重，给出带原始出处的候选方向和避坑清单 |
| `architect` | Codex | 写实验方案，等评审通过后再动手写实验代码 |
| `runner` | Antigravity | 跑冒烟测试、跑正式实验、算统计并整理只读结果包 |
| `reviewer` | Codex | 独立把关（只读不改文件），检查实验设计和最终结果有没有硬伤 |
| `auditor` | Codex | 站在审稿人角度挑刺，重算原始数据、查图表，给出稳妥的论文写法 |
| `writer` | Antigravity | 对照核对表写论文、去 AI 味、查证真实引文并打包投稿文件 |

## 目录结构

```text
.
├── bots/                     # 7 个 Bot 的配置（SOUL.md）与配套技能（skills/）
├── PROJECT_TEMPLATE.md       # 单个课题的记录模板（换课题不串台）
├── 双击一键安装.bat            # Windows 一键安装入口
├── install.ps1               # Windows 安装脚本（支持 -DryRun / -SkipWriter）
├── install.sh                # macOS / Linux 安装脚本（支持 --dry-run / --skip-writer）
├── LICENSE                   # GNU GPL-3.0 协议全文
└── THIRD_PARTY_LICENSES.md   # 第三方技能归属与非官方声明
```

## 常见问题

- **已经建过这 7 个 Bot**：直接运行一次安装脚本即可更新（加 `-SkipWriter` 或 `--skip-writer` 可保留你原有的 `writer`）。
- **会不会覆盖我的原有数据**：脚本只更新 `SOUL.md`（自动备份为 `SOUL.md.bak.<时间戳>`）和模板自带的技能，不会动你的 `bot.json`、`MEMORY.md`、聊天记录和自己装的其他技能。
- **在系统终端敲 `orca` 提示找不到命令**：这是正常的，`orca` 命令只在 Bot 运行时自动生效，不需要手动配环境变量。

## 协议与免责声明

- **开源协议**：本项目原创的 `SOUL.md`、自研技能和安装脚本采用 **[GNU GPL-3.0](LICENSE)** 协议，修改或二次分发须保持同样开源，禁止闭源打包售卖。
- **第三方与非官方声明**：本项目为社区自制配置模板，**与 Orca、Antigravity、Codex、Overleaf 及任何期刊出版商均无官方关系**；`bots/writer/skills/` 中随附的第三方开源技能归原作者所有，详见 [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)。
- **免责声明**：本仓库按“现状”提供，不保证论文录用，不对本机运行故障、API/算力费用或第三方服务变动负责；论文数据真实性、引文准确性、涉密数据保护及目标期刊的 AI 披露要求由使用者自行负责。

# Orca Research Bots

一套跑在 **Orca Desktop** 里的科研 Bot 配置（共 7 个角色）。装好后，查文献、设计实验、写代码、跑统计、核对数据、改论文可以直接在群里自动接力，不用来回复制粘贴。

## 需要什么环境

- **软件**：[Orca Desktop](https://orca.dev)（Windows / macOS / Linux 都支持）
- **账号**：在 Orca 里配好 **Antigravity** 和 **Codex**（干活跑命令的用 Antigravity，设计/审稿/写代码的用 Codex，避开 Windows 下 Codex 调 Orca 命令报权限错）
- **硬件**：没有独立显卡、没装 LaTeX 也能用（写完论文可直接导出压缩包丢进 Overleaf 编译，或转 Word）

适合计算机/AI、数据分析、生信统计、工程仿真、社科实证、文献综述等需要写代码或处理数据的科研课题；需要动手进实验室的课题，也可以用它做前期查重、实验统计设计和后期画图写稿。

## 怎么安装（4 步）

> Windows 解压前如果系统拦截，右键压缩包「属性 → 勾选解除锁定」即可。

1. 打开 Orca，点左侧 `+` 新建一个 Bot，名字填 **`lead`**，模型选 **Antigravity**。
2. 运行安装脚本：
   - Windows：直接双击 **`双击一键安装.bat`**（找不到 `.orca\bots` 目录时把文件夹拖进窗口就行）
   - macOS / Linux：终端执行 `bash install.sh`
3. 回到 Orca，在 `lead` 聊天框发一句 **`初始化团队`**，点完弹出的 6 张创建卡片；建好后再运行一次第 2 步的安装脚本。
4. 在 Orca 建一个群，把 7 个 Bot 全拉进去，输入框左下角选 **`回复: lead`**，发一句就能开跑：
   ```text
   @lead 新课题：<写你的研究想法>，项目目录：<找个空文件夹粘贴路径>，目标期刊：<可选，如 TMLR 英文双盲 LaTeX>
   ```

## 7 个 Bot 各自干什么

| 名字 | 模型 | 干什么 |
| :--- | :--- | :--- |
| `lead` | Antigravity | 总管，负责拆任务、派活、催进度，卡住时通知你拍板 |
| `scout` | Antigravity | 查文献、查重，帮你想靠谱的研究方向（所有结论必须带出处） |
| `architect` | Codex | 写实验设计方案，评审通过后再动手写实验代码 |
| `runner` | Antigravity | 跑冒烟测试、跑正式实验、算统计、打包只读结果 |
| `reviewer` | Codex | 独立把关，只读不改文件，检查实验设计和最终结果有没有硬伤 |
| `auditor` | Codex | 挑刺的审稿人，重算原始数据、检查图表，定好论文怎么写不翻车 |
| `writer` | Antigravity | 照着结果核对表写论文、去 AI 味、查真实引文、打包投稿文件 |

## 几点说明

- 已经建过这 7 个 Bot 的，直接跑一次安装脚本就行（想保留原来的 `writer`，执行 `.\install.ps1 -SkipWriter` 或 `bash install.sh --skip-writer`）。
- 脚本只更新 `SOUL.md`（会自动备份旧文件）和模板自带的技能，不会动你的账号、聊天记录和自己装的其他技能。
- 在系统命令行敲 `orca` 提示找不到命令是正常的，`orca` 命令只在 Bot 运行时自动生效。

## 协议与免责

- **原创部分协议**：本仓库原创的 `SOUL.md`、流程技能和安装脚本采用 [GPL-3.0](LICENSE) 协议，禁止改完闭源倒卖。
- **非本项目所有**：本项目只是社区自制配置模板，**与 Orca、Antigravity、Codex、Overleaf 及任何期刊出版商均无官方关系**；`bots/writer/skills/` 中随附的第三方开源技能归原作者所有，详见 [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)。
- **使用风险自担**：软件按“现状”提供，不保证论文录用，也不对本机运行故障、API/算力费用或第三方服务条款变动负责；论文数据真实性、引文核验、涉密数据保护及期刊 AI 披露要求均由使用者自行负责。


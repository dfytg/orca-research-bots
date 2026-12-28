<#
.SYNOPSIS
    安全安装 Orca 原生星型科研 Bots 模板（v3），支持多路径自动探测、拖拽路径输入与全自动备份。
.DESCRIPTION
    - 自动探测本机 Orca bots 目录（ORCA_HOME\bots、USERPROFILE\.orca\bots）；找不到时支持直接拖入文件夹路径
    - 仅向已在 Orca 中注册的 Bot（含 bot.json）注入 SOUL.md 与模板 skills/，不伪造 bot.json
    - 自动备份现有 SOUL.md（*.bak.<timestamp>），绝不删除用户自有其他 skills
    - 绝不触碰 bot.json、AGENTS.md、CLAUDE.md、MEMORY.md
.EXAMPLE
    .\install.ps1 -DryRun
    .\install.ps1
    .\install.ps1 -TargetDir "D:\custom\.orca\bots" -SkipWriter
#>
[CmdletBinding()]
param(
    [string]$TargetDir = "",
    [switch]$DryRun,
    [switch]$SkipWriter
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$TemplateRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceBotsDir = Join-Path $TemplateRoot "bots"
$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

$Bots = @("lead", "scout", "architect", "runner", "reviewer", "auditor", "writer")
if ($SkipWriter) {
    $Bots = $Bots | Where-Object { $_ -ne "writer" }
}

Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "   Orca 科研多智能体一键安装器 (v3 星型自动版)" -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan

# 1. 自动探测 Orca bots 目录
if ([string]::IsNullOrWhiteSpace($TargetDir)) {
    $candidates = @()
    if (-not [string]::IsNullOrWhiteSpace($env:ORCA_HOME)) {
        $candidates += (Join-Path $env:ORCA_HOME "bots")
    }
    if (-not [string]::IsNullOrWhiteSpace($env:USERPROFILE)) {
        $candidates += (Join-Path $env:USERPROFILE ".orca\bots")
    }
    if (-not [string]::IsNullOrWhiteSpace($env:HOME)) {
        $candidates += (Join-Path $env:HOME ".orca\bots")
    }

    foreach ($cand in ($candidates | Select-Object -Unique)) {
        if (Test-Path -LiteralPath $cand) {
            $TargetDir = $cand
            break
        }
    }
}

# 若未探测到，允许用户直接拖入或粘贴目录路径（仅非 DryRun 交互模式）
if ([string]::IsNullOrWhiteSpace($TargetDir) -or (-not (Test-Path -LiteralPath $TargetDir))) {
    Write-Host "[提示] 未在默认位置找到 Orca 的 bots 目录（通常在 C:\Users\<用户名>\.orca\bots）。" -ForegroundColor Yellow
    if ($DryRun) {
        Write-Host "[演练终止] 请通过 -TargetDir 参数指定实际的 .orca\bots 路径后再预览。" -ForegroundColor Yellow
        exit 0
    }
    Write-Host "你可以直接把 .orca\bots 文件夹拖进本窗口（或粘贴路径）后按回车；" -ForegroundColor Cyan
    Write-Host "如果还没安装/打开过 Orca，直接按回车退出即可：" -ForegroundColor Cyan
    $manual = Read-Host "请输入 .orca\bots 路径"
    $manual = $manual.Trim().Trim('"').Trim("'")
    if ([string]::IsNullOrWhiteSpace($manual)) {
        Write-Host "请先打开 Orca，点击左侧 '+' 新建名为 lead 的 Bot（选 Antigravity），再重新双击 [双击一键安装.bat]。" -ForegroundColor Yellow
        exit 0
    }
    if (-not (Test-Path -LiteralPath $manual)) {
        Write-Host "[错误] 路径不存在：$manual" -ForegroundColor Red
        exit 1
    }
    $TargetDir = $manual
}

Write-Host "模板来源 : $SourceBotsDir"
Write-Host "目标目录 : $TargetDir"
Write-Host "运行模式 : $(if ($DryRun) { '演练预览 (不修改任何文件)' } else { '正式安装 (自动备份旧文件，保留自有技能)' })"
Write-Host ""

$installedBots = @()
$missingBots = @()

foreach ($bot in $Bots) {
    $srcBot = Join-Path $SourceBotsDir $bot
    $dstBot = Join-Path $TargetDir $bot
    $dstBotJson = Join-Path $dstBot "bot.json"
    $srcSoul = Join-Path $srcBot "SOUL.md"
    $dstSoul = Join-Path $dstBot "SOUL.md"
    $srcSkills = Join-Path $srcBot "skills"
    $dstSkills = Join-Path $dstBot "skills"

    if (-not (Test-Path -LiteralPath $srcSoul)) {
        throw "模板文件缺失：$srcSoul"
    }

    if (-not (Test-Path -LiteralPath $dstBotJson)) {
        $missingBots += $bot
        Write-Host "[未创建] bot:$bot（Orca 中尚未注册，跳过）" -ForegroundColor DarkYellow
        continue
    }

    if (Test-Path -LiteralPath $dstSoul) {
        $backupSoul = "$dstSoul.bak.$Timestamp"
        if ($DryRun) {
            Write-Host "[预览] 备份 $bot\SOUL.md -> $(Split-Path -Leaf $backupSoul)"
        } else {
            Copy-Item -LiteralPath $dstSoul -Destination $backupSoul -Force
        }
    }

    if ($DryRun) {
        Write-Host "[预览] 注入 $bot\SOUL.md 并增量同步模板 skills/" -ForegroundColor Green
    } else {
        Copy-Item -LiteralPath $srcSoul -Destination $dstSoul -Force
        if (Test-Path -LiteralPath $srcSkills) {
            New-Item -ItemType Directory -Force -Path $dstSkills | Out-Null
            # 仅增量覆盖模板自带的子技能目录，绝不删除用户原有的其他自定义 skills
            Get-ChildItem -LiteralPath $srcSkills -Directory | ForEach-Object {
                $targetSkillSub = Join-Path $dstSkills $_.Name
                New-Item -ItemType Directory -Force -Path $targetSkillSub | Out-Null
                Copy-Item -Path (Join-Path $_.FullName "*") -Destination $targetSkillSub -Recurse -Force
            }
        }
        Write-Host "[完成] 已更新 bot:$bot（SOUL.md + 模板 skills）" -ForegroundColor Green
    }

    $installedBots += $bot
}

Write-Host ""
Write-Host "-----------------------------------------------------" -ForegroundColor Cyan
if ($missingBots.Count -eq 0) {
    if ($DryRun) {
        Write-Host "预览完成：全部 $($installedBots.Count) 个 Bot 均已就绪，未修改任何文件。" -ForegroundColor Green
    } else {
        Write-Host "安装全部完成！共更新 $($installedBots.Count) 个 Bot。" -ForegroundColor Green
        Write-Host ""
        Write-Host "接下来在 Orca 中的 2 步用法：" -ForegroundColor Cyan
        Write-Host "  1. 核对模型绑定：lead / scout / runner / writer 选 Antigravity；architect / reviewer / auditor 选 Codex。"
        Write-Host "  2. 在群组里确认底部 [回复: lead] 或开头写 @lead，直接复制下面这句发出去："
        Write-Host ""
        Write-Host "     @lead 新课题：<你的研究主题>，项目目录：<空文件夹绝对路径>，目标期刊/格式：<可选>" -ForegroundColor White
    }
} elseif ($installedBots -contains "lead") {
    Write-Host "已成功安装 $($installedBots.Count) 个 Bot：$($installedBots -join ', ')" -ForegroundColor Green
    Write-Host "还缺少 $($missingBots.Count) 个 Bot：$($missingBots -join ', ')" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "小白极简下一步（无需手动配置 6 个模型）：" -ForegroundColor Cyan
    Write-Host "  1. 打开 Orca，点进 lead 的聊天框，直接发送：初始化团队"
    Write-Host "  2. lead 会自动弹出缺失 Bot 的一键创建卡片，依次点 [Create bot] 完成创建。"
    Write-Host "  3. 建完后，回来再双击一次 [双击一键安装.bat]，即可把全部规则和技能灌入！"
} else {
    Write-Host "检测到还没有创建核心调度 Bot [lead]。" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "请按以下 3 步开始：" -ForegroundColor Cyan
    Write-Host "  1. 打开 Orca，点击左侧 '+' -> 新建 bot，名字填 lead，智能体选 Antigravity。"
    Write-Host "  2. 建好后双击 [双击一键安装.bat] 注入 lead。"
    Write-Host "  3. 在 Orca 中对 lead 发一句 [初始化团队]，一键创建其余 6 个队友！"
}
Write-Host "-----------------------------------------------------" -ForegroundColor Cyan

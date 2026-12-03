# 新建一篇文章，自动放进对应栏目目录，并写好 front matter
#
# 用法（在仓库根目录执行）：
#   .\new-post.ps1 -Title "Jekyll 的 permalink 怎么配" -Slug jekyll-permalink
#   .\new-post.ps1 -Title "MongoDB 索引优化" -Slug mongodb-index -Column 工作笔记
#   .\new-post.ps1 -Title "Daily log" -Column 每日工作 -Date 2026-12-04
#
# 参数：
#   -Title   文章标题，必填。可以中文，会原样写进 front matter。
#   -Slug    文件名里的英文部分，决定最终 URL。标题是中文时必须给。
#   -Column  栏目名，必须是 _config.yml 里 columns 定义过的，默认「工作笔记」。
#   -Date    日期，默认今天，格式 yyyy-MM-dd。文件名前缀和 URL 都用它。
#
# 说明：Jekyll 的 URL 只由日期和文件名决定，跟子目录无关。
#       所以 Slug 一旦定下、文章发布后就别改，改了等于换链接。

param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Title,

    [string]$Slug,

    [string]$Column = '工作笔记',

    [string]$Date = (Get-Date -Format 'yyyy-MM-dd')
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$configPath = Join-Path $root '_config.yml'
$postsDir = Join-Path $root '_posts'

# --- 1. 从 _config.yml 读栏目列表，避免脚本和配置各写一份 ---
$config = Get-Content -LiteralPath $configPath -Encoding UTF8
$columns = @()
$inColumns = $false
foreach ($line in $config) {
    if ($line -match '^columns\s*:') { $inColumns = $true; continue }
    if ($inColumns) {
        if ($line -match '^\s*-\s*title\s*:\s*(.+)$') {
            $columns += $Matches[1].Trim().Trim('"', "'")
        } elseif ($line -match '^\S' -and $line.Trim() -ne '') {
            break   # 遇到下一个顶级键，栏目块结束
        }
    }
}

if ($columns.Count -eq 0) {
    "错误：_config.yml 里没读到 columns 定义。"
    exit 1
}

if ($Column -notin $columns) {
    "错误：栏目「$Column」不在 _config.yml 的 columns 里。"
    "可选栏目：$($columns -join ' / ')"
    exit 1
}

# --- 2. 校验日期 ---
$parsed = [datetime]::MinValue
if (-not [datetime]::TryParse($Date, [ref]$parsed)) {
    "错误：日期「$Date」无法识别，要 yyyy-MM-dd 格式。"
    exit 1
}
$Date = $parsed.ToString('yyyy-MM-dd')

# --- 3. 推导 Slug ---
if (-not $Slug) {
    $derived = ($Title.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
    if ($derived) { $Slug = $derived }
}
if (-not $Slug) {
    "错误：标题里没有可用的英文字符，请用 -Slug 指定文件名，例如 -Slug my-first-post"
    exit 1
}
$Slug = ($Slug.ToLower() -replace '[^a-z0-9\-]+', '-') -replace '-{2,}', '-' -replace '^-|-$', ''

# --- 4. 组装路径，拒绝覆盖已有文件 ---
$targetDir = Join-Path $postsDir $Column
if (-not (Test-Path -LiteralPath $targetDir)) {
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
}
$file = Join-Path $targetDir "$Date-$Slug.md"

if (Test-Path -LiteralPath $file) {
    "错误：文件已存在，没有覆盖：$file"
    exit 1
}

# --- 5. 写文件（front matter 里的引号要转义，UTF-8 无 BOM）---
$yamlTitle = $Title -replace '\\', '\\' -replace '"', '\"'
$body = @"
---
layout: post
title: "$yamlTitle"
categories: $Column
---

在这里写正文。
"@

[System.IO.File]::WriteAllText($file, $body, (New-Object System.Text.UTF8Encoding($false)))

# --- 6. 输出结果和下一步 ---
$link = "/$($Date -replace '-', '/')/$Slug.html"
"已创建：$file"
""
"栏目：$Column"
"本地预览：http://127.0.0.1:4000$link"
"线上地址：https://howardqin.github.io/blog$link"
""
"下一步："
"  1. 编辑上面这个文件写正文"
"  2. .\serve-local.ps1            启动本地预览"
"  3. .\check-posts.ps1            确认目录与分类一致"
"  4. git add -A; git commit -m `"新文章：$Title`"; git push origin master"

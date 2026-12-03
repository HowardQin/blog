# 检查 _posts 目录结构是否与文章分类一致
#
# 规则：文章所在的子目录名 == 文章 front matter 里的第一个 category；
#       没有写 categories 的文章，应放在名为「未分类」的目录里。
#       直接散落在 _posts 根目录下的文章也算不合规。
#
# 用法（在仓库根目录执行）：
#   .\check-posts.ps1
#   .\check-posts.ps1 -Fix    # 按 category 自动移动到对应目录
#
# 退出码：0 全部合规；1 存在不合规项。

param(
    [switch]$Fix
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$postsDir = Join-Path $root '_posts'
$uncategorizedDir = '未分类'

$files = Get-ChildItem -LiteralPath $postsDir -Recurse -File |
    Where-Object { $_.Extension -in '.md', '.markdown' }

$problems = @()

foreach ($file in $files) {
    $rel = $file.FullName.Substring($postsDir.Length + 1)
    $parts = $rel -split '\\'
    $folder = if ($parts.Count -gt 1) { $parts[0] } else { '' }

    # 取 front matter 里的 categories
    $head = Get-Content -LiteralPath $file.FullName -TotalCount 30 -Encoding UTF8
    $inFrontMatter = $false
    $closingIndex = -1
    $category = $null
    for ($i = 0; $i -lt $head.Count; $i++) {
        $line = $head[$i]
        if ($i -eq 0 -and $line.Trim() -eq '---') { $inFrontMatter = $true; continue }
        if ($inFrontMatter -and $line.Trim() -eq '---') { $closingIndex = $i; break }
        if ($inFrontMatter -and $line -match '^\s*categories\s*:\s*(.+)$') {
            $raw = $Matches[1].Trim()
            if ($raw.StartsWith('[')) {
                $category = ($raw.Trim('[', ']') -split ',')[0].Trim()
            } else {
                $category = ($raw -split '\s+')[0]
            }
        }
    }

    if ($closingIndex -lt 0) {
        $problems += [pscustomobject]@{ 文件 = $rel; 问题 = '缺少 front matter'; 期望目录 = $uncategorizedDir }
        continue
    }

    $expected = if ($category) { $category } else { $uncategorizedDir }

    if ($folder -ne $expected) {
        $problems += [pscustomobject]@{
            文件   = $rel
            问题   = if ($folder) { "目录「$folder」与分类「$expected」不一致" } else { '直接放在 _posts 根目录下' }
            期望目录 = $expected
        }
    }
}

if ($problems.Count -eq 0) {
    "全部合规：$($files.Count) 篇文章都在与分类同名的目录里。"
    exit 0
}

"发现 $($problems.Count) 处不合规："
$problems | Format-Table -AutoSize | Out-String -Width 200 | Write-Host

if ($Fix) {
    foreach ($p in $problems) {
        $src = Join-Path $postsDir $p.文件
        if (-not (Test-Path -LiteralPath $src)) { continue }
        $dir = Join-Path $postsDir $p.期望目录
        if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        Move-Item -LiteralPath $src -Destination $dir -Force
        "已移动：$($p.文件) -> $($p.期望目录)\"
    }
    exit 0
}

'（加 -Fix 可以按分类自动归位）'
exit 1

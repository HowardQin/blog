# 本地预览启动脚本
# 用法：在仓库根目录执行  .\serve-local.ps1
#   参数：.\serve-local.ps1 -Port 4001     指定端口
#         .\serve-local.ps1 -NoLiveReload  关闭自动刷新
#
# 作用：叠加 _config.dev.yml，把 baseurl 置空，避免本地访问时
#       CSS / 图片 / 站内链接全部 404 的问题。

param(
    [int]$Port = 4000,
    [switch]$NoLiveReload
)

Set-Location -LiteralPath $PSScriptRoot

$args = @(
    "exec", "jekyll", "serve",
    "--config", "_config.yml,_config.dev.yml",
    "--port", "$Port"
)
if (-not $NoLiveReload) { $args += "--livereload" }

Write-Host "启动本地预览： http://localhost:$Port/" -ForegroundColor Green
& bundle @args

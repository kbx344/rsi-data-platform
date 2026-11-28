# 启动前端（Windows）
# 用法：在 rsi-flow-platform 目录执行  .\setup-frontend.ps1
# 作用：检查/补 clone 同级编排框架 rsi-flow-visual，然后 pnpm install

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$vis = Join-Path (Split-Path $root -Parent) 'rsi-flow-visual'

if (-not (Test-Path $vis)) {
  Write-Host "同级缺少 rsi-flow-visual，正在 clone…"
  & git clone https://github.com/kbx344/rsi-data-visual.git $vis
} else {
  Write-Host "已存在同级目录：$vis"
}

if (-not (Test-Path (Join-Path $vis 'dist\index.js'))) {
  Write-Warning "rsi-flow-visual 缺少 dist/index.js，请到该目录执行：yarn install; yarn build"
}

Write-Host "安装依赖…"
Push-Location $root
& pnpm install
Pop-Location

Write-Host ""
Write-Host "完成。下一步："
Write-Host "  1) 先启动后端（rsi-data-spring-boot，端口 39910）"
Write-Host "  2) 在本目录执行  pnpm dev"
Write-Host "  3) 浏览器打开  http://localhost:3000"

# Setup and start the frontend (Windows)
# Usage: run this from the rsi-data-platform folder:  .\setup-frontend.ps1
# It makes sure the sibling folder "rsi-data-visual" exists, then runs pnpm install.

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$parent = Split-Path $root -Parent
$vis = Join-Path $parent 'rsi-data-visual'

if (-not (Test-Path $vis)) {
    Write-Host "Sibling folder rsi-data-visual not found, cloning it ..."
    & git clone https://github.com/kbx344/rsi-data-visual.git $vis
} else {
    Write-Host "Found sibling folder: $vis"
}

if (-not (Test-Path (Join-Path $vis 'dist\index.js'))) {
    Write-Warning "rsi-data-visual\dist\index.js is missing. Run 'pnpm install; pnpm build' in that folder."
}

Write-Host "Installing dependencies ..."
Push-Location $root
& pnpm install
Pop-Location

Write-Host ""
Write-Host "Done. Next steps:"
Write-Host "  1) start the backend first (rsi-data-spring-boot, port 39910)"
Write-Host "  2) in this folder run:  pnpm dev"
Write-Host "  3) open http://localhost:3000"

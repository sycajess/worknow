# Deploy WorkNow legal pages to Firebase Hosting.
# From repo root: .\scripts\deploy-hosting.ps1

$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")

Get-ChildItem -Force -Filter "firebase-debug*.log" -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue

Write-Host "Deploying Firebase Hosting (public/legal)..." -ForegroundColor Cyan
$output = firebase deploy --only hosting 2>&1 | Tee-Object -Variable deployOutput
$text = ($deployOutput | Out-String)

if ($text -notmatch "Deploy complete!") {
  Write-Host $text
  exit 1
}

if ($LASTEXITCODE -ne 0) {
  Write-Host ""
  Write-Host "Hosting release finished, but the Firebase CLI exited with code $LASTEXITCODE." -ForegroundColor Yellow
  Write-Host "This is a known CLI cleanup bug on Windows; your files were still deployed." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Hosting deploy complete." -ForegroundColor Green
Write-Host "  Terms:   https://worknow-3af75.web.app/legal/terms.html"
Write-Host "  Privacy: https://worknow-3af75.web.app/legal/privacy.html"

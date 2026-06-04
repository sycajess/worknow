# Build + deploy WorkNow Stripe billing (run after secrets are set).
# From repo root: .\scripts\deploy-stripe-billing.ps1

$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")

Write-Host "Building functions..." -ForegroundColor Cyan
Push-Location functions
npm run build
if ($LASTEXITCODE -ne 0) { Pop-Location; exit $LASTEXITCODE }
Pop-Location

Write-Host "Deploying Firestore rules + Stripe functions..." -ForegroundColor Cyan
firebase deploy --only `
  firestore:rules,`
  functions:createEmployerSubscriptionCheckoutSession,`
  functions:createEmployerBillingPortalSession,`
  functions:stripeWebhook

if ($LASTEXITCODE -ne 0) {
  Write-Host ""
  Write-Host "If deploy failed on STRIPE_WEBHOOK_SECRET:" -ForegroundColor Yellow
  Write-Host "  1. stripe login" -ForegroundColor White
  Write-Host "  2. stripe listen --print-secret" -ForegroundColor White
  Write-Host "  3. firebase functions:secrets:set STRIPE_WEBHOOK_SECRET" -ForegroundColor White
  Write-Host "  4. Re-run this script" -ForegroundColor White
  exit $LASTEXITCODE
}

Write-Host "Deploy complete." -ForegroundColor Green

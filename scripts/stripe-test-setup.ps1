# WorkNow — Stripe TEST mode setup (Windows)
# Run from repo root: .\scripts\stripe-test-setup.ps1

$ErrorActionPreference = "Stop"
$ProjectId = "worknow-3af75"
$Region = "us-central1"

Write-Host ""
Write-Host "=== WorkNow Stripe TEST setup ===" -ForegroundColor Cyan
Write-Host ""

# 1) Stripe CLI
$stripe = Get-Command stripe -ErrorAction SilentlyContinue
if (-not $stripe) {
  Write-Host "Stripe CLI not found. Install:" -ForegroundColor Yellow
  Write-Host "  winget install Stripe.StripeCli" -ForegroundColor White
  Write-Host "Then open a NEW terminal and run this script again." -ForegroundColor Yellow
  exit 1
}
Write-Host "[OK] Stripe CLI: $(stripe --version)" -ForegroundColor Green

Write-Host ""
Write-Host "Step A — Stripe Dashboard (TEST mode toggle ON):" -ForegroundColor Cyan
Write-Host "  1. Developers -> API keys -> copy Secret key (sk_test_...)" -ForegroundColor White
Write-Host "  2. Products -> create employer monthly product + Price -> copy price_..." -ForegroundColor White
Write-Host ""

Write-Host "Step B — Firebase secrets & params (paste when prompted):" -ForegroundColor Cyan
Write-Host "  firebase functions:secrets:set STRIPE_SECRET_KEY" -ForegroundColor White
Write-Host "  firebase functions:params:set STRIPE_EMPLOYER_MONTHLY_PRICE_ID=`"price_XXXX`"" -ForegroundColor White
Write-Host "  firebase functions:params:set APP_PUBLIC_BASE_URL=`"https://$ProjectId.web.app`"" -ForegroundColor White
Write-Host ""
Write-Host "  STRIPE_WEBHOOK_SECRET: set AFTER stripe listen (Step D) prints whsec_..." -ForegroundColor White
Write-Host "  firebase functions:secrets:set STRIPE_WEBHOOK_SECRET" -ForegroundColor White
Write-Host ""

Write-Host "Step C — Build & deploy billing functions:" -ForegroundColor Cyan
Write-Host "  cd functions; npm run build; cd .." -ForegroundColor White
Write-Host "  firebase deploy --only functions:createEmployerSubscriptionCheckoutSession,functions:createEmployerBillingPortalSession,functions:stripeWebhook,firestore:rules" -ForegroundColor White
Write-Host ""

Write-Host "Step D — Local webhook listener (NOT localhost:4242):" -ForegroundColor Cyan
Write-Host "  Option 1 — Forward to DEPLOYED function (easiest):" -ForegroundColor Yellow
$deployedUrl = "https://$Region-$ProjectId.cloudfunctions.net/stripeWebhook"
Write-Host "    stripe listen --forward-to $deployedUrl" -ForegroundColor White
Write-Host ""
Write-Host "  Option 2 — Forward to Firebase emulator (run emulator in another terminal first):" -ForegroundColor Yellow
$emulatorUrl = "http://127.0.0.1:5001/$ProjectId/$Region/stripeWebhook"
Write-Host "    firebase emulators:start --only functions" -ForegroundColor White
Write-Host "    stripe listen --forward-to $emulatorUrl" -ForegroundColor White
Write-Host ""
Write-Host "  Copy the 'whsec_...' from stripe listen output -> STRIPE_WEBHOOK_SECRET secret." -ForegroundColor White
Write-Host "  Redeploy stripeWebhook after setting the secret if you use Option 1." -ForegroundColor White
Write-Host ""

Write-Host "Step E — Test events (subscriptions, not payment_intent):" -ForegroundColor Cyan
Write-Host "  stripe trigger checkout.session.completed" -ForegroundColor White
Write-Host "  stripe trigger customer.subscription.updated" -ForegroundColor White
Write-Host ""
Write-Host "Best test: employer app -> Subscribe with Stripe (test card 4242...)." -ForegroundColor Green
Write-Host ""

$runListen = Read-Host "Start 'stripe listen' now against DEPLOYED webhook? (y/N)"
if ($runListen -eq "y" -or $runListen -eq "Y") {
  Write-Host "Logging in to Stripe (browser) if needed..." -ForegroundColor Cyan
  stripe login
  Write-Host ""
  Write-Host "Listening... Copy whsec_... then: firebase functions:secrets:set STRIPE_WEBHOOK_SECRET" -ForegroundColor Yellow
  stripe listen --forward-to $deployedUrl `
    --events checkout.session.completed,customer.subscription.created,customer.subscription.updated,customer.subscription.deleted,invoice.payment_failed
}

# Forwards Stripe TEST webhooks to WorkNow Firebase (deployed stripeWebhook).
# Usage: .\scripts\stripe-listen-local.ps1

$ProjectId = "worknow-3af75"
$Region = "us-central1"
$url = "https://$Region-$ProjectId.cloudfunctions.net/stripeWebhook"

Write-Host "Forwarding Stripe events -> $url" -ForegroundColor Cyan
Write-Host "Copy whsec_... from output, then:" -ForegroundColor Yellow
Write-Host "  firebase functions:secrets:set STRIPE_WEBHOOK_SECRET" -ForegroundColor White
Write-Host ""

stripe listen --forward-to $url `
  --events checkout.session.completed,customer.subscription.created,customer.subscription.updated,customer.subscription.deleted,invoice.payment_failed

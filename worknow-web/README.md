# WorkNow Web (React)

Marketing landing page + admin dashboard UI, built from [Banani flow `4H42LxvEOIVr`](https://app.banani.co/flow/4H42LxvEOIVr).

This is **separate from the Flutter app** (`web/` is Flutter web; this folder is the standalone React site).

## Routes

| Path | Screen |
|------|--------|
| `/` | Marketing landing (hero, features, FAQ, terms, privacy, download) |
| `/admin` | Admin dashboard overview (Banani UI; wire to Firebase later) |

## Dev

```bash
cd worknow-web
npm install
npm run dev
```

## Build & deploy

```bash
cd worknow-web
npm run build
firebase deploy --only hosting
```

Firebase Hosting serves `worknow-web/dist` with SPA rewrites.

## Store links

Edit `src/config/storeLinks.js` when App Store / Play Store URLs are ready.

## Refresh from Banani

1. Export designs via Banani MCP (flow `4H42LxvEOIVr`) → save to `tools/banani-export-4H42LxvEOIVr.json`
2. Run: `node tools/import_banani_website.mjs`

Raw exports also land in `design/banani/worknow-website/`.

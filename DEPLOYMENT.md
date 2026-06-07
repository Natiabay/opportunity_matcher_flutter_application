# ScholarPath Firebase Deployment Guide

Deploy the ScholarPath Flutter web app, Cloud Functions, Firestore rules, and Storage rules to the `opportunities-sites` Firebase project.

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x+)
- [Firebase CLI](https://firebase.google.com/docs/cli): `npm install -g firebase-tools`
- Firebase project access: **opportunities-sites**
- Node.js 20+ (for Cloud Functions)
- Optional: [n8n](https://n8n.io/) instance for Telegram/LinkedIn ingestion

## 1. Authenticate & Select Project

```bash
firebase login
cd "/home/natnael/Desktop/Flutter application"
firebase use opportunities-sites
```

## 2. Install Function Dependencies

```bash
cd functions
npm install
npm run build
cd ..
```

## 3. Set Cloud Function Secrets

Set the ingestion API key (required for the n8n webhook) and Gemini key (optional, improves enrichment):

```bash
firebase functions:secrets:set INGEST_API_KEY
# Enter a strong random key when prompted — save it for n8n

firebase functions:secrets:set GEMINI_API_KEY
# Enter your Google AI Studio / Gemini API key
```

Grant secret access is handled automatically on deploy when using `defineSecret` in the functions code.

## 4. Build Flutter Web

```bash
flutter pub get
flutter build web --release
```

Output is written to `build/web/` (configured in `firebase.json` hosting).

## 5. Deploy Everything

```bash
firebase deploy
```

Or deploy selectively:

```bash
firebase deploy --only hosting
firebase deploy --only functions
firebase deploy --only firestore:rules,firestore:indexes
firebase deploy --only storage
```

### Deployed Cloud Functions

| Function | Type | Description |
|----------|------|-------------|
| `ingestOpportunity` | HTTPS (POST) | Webhook for n8n/automation ingestion |
| `scrapeRssFeeds` | Scheduled (every 6h) | Scrapes opportunitydesk, scholars4dev, afterschoolafrica RSS |
| `verifyOpportunity` | Callable | Re-verify an opportunity by ID |
| `onUserProfileUpdate` | Firestore trigger | Placeholder for future AI matching |

**ingestOpportunity URL** (after deploy):

```
https://europe-west1-opportunities-sites.cloudfunctions.net/ingestOpportunity
```

**Request format:**

```json
POST /ingestOpportunity
Headers:
  Content-Type: application/json
  x-api-key: <your INGEST_API_KEY>

Body:
{
  "title": "Fulbright Foreign Student Program",
  "rawDescription": "Aggregator post text with links...",
  "sourceUrl": "https://t.me/opportunitiescircleofficial/1234",
  "aggregatorSource": "telegram:opportunitiescircleofficial",
  "externalLinks": [
    "https://fulbright.state.gov/",
    "https://t.me/opportunitiescircleofficial/1234"
  ]
}
```

## 6. n8n Workflow Setup

Import the workflow template:

```
n8n/opportunity-ingestion-workflow.json
```

### Environment Variables (n8n)

| Variable | Value |
|----------|-------|
| `SCHOLARPATH_INGEST_URL` | `https://europe-west1-opportunities-sites.cloudfunctions.net/ingestOpportunity` |
| `SCHOLARPATH_INGEST_API_KEY` | Same value as `INGEST_API_KEY` secret |

### Monitored Sources

The workflow polls RSS bridges for these channels:

| Source | Channel / Profile | aggregatorSource |
|--------|-------------------|------------------|
| Telegram | [@opportunitiescircleofficial](https://t.me/opportunitiescircleofficial) | `telegram:opportunitiescircleofficial` |
| Telegram | [@opcorners](https://t.me/opcorners) | `telegram:opcorners` |
| Telegram | [@opportunity_alerts](https://t.me/opportunity_alerts) | `telegram:opportunity_alerts` |
| LinkedIn | [scholarshippk](https://www.linkedin.com/in/scholarshippk/) | `linkedin:scholarshippk` |

RSS bridges use [RSSHub](https://rsshub.app/) (`rsshub.app/telegram/channel/...` and `rsshub.app/linkedin/in/...`). If RSSHub is rate-limited, host your own instance or swap URLs in the **Set Feed Sources** node.

### Workflow Nodes

1. **Every 2 Hours** — Schedule Trigger
2. **Set Feed Sources** — Defines Telegram/LinkedIn RSS URLs
3. **Split Sources** — Processes each feed independently
4. **Fetch RSS Feed** — HTTP Request to RSS bridge
5. **Parse RSS Items** — Function node extracts title, description, links
6. **Filter Valid Items** — Skips empty titles
7. **POST ingestOpportunity** — Sends JSON to Cloud Function with `x-api-key` header

### Manual Test (curl)

```bash
curl -X POST \
  "https://europe-west1-opportunities-sites.cloudfunctions.net/ingestOpportunity" \
  -H "Content-Type: application/json" \
  -H "x-api-key: YOUR_INGEST_API_KEY" \
  -d '{
    "title": "Test Scholarship",
    "rawDescription": "Apply at https://example.edu/scholarship before 31 December 2026",
    "sourceUrl": "https://t.me/opportunitiescircleofficial/1",
    "aggregatorSource": "telegram:opportunitiescircleofficial",
    "externalLinks": ["https://example.edu/scholarship"]
  }'
```

## 7. Firestore & Storage Rules Summary

- **`/opportunities`**: Authenticated users can read; writes only via Admin SDK (Cloud Functions)
- **`/users/{userId}`**: Users read/write their own profile and subcollections
- **Storage `users/{userId}/cv/`**: Users read/write their own CV files (PDF/DOC, max 10 MB)

## 8. Verify Deployment

```bash
# Check function logs
firebase functions:log --only ingestOpportunity

# Open hosted app
firebase open hosting:site
```

Confirm opportunities appear in Firestore Console → `opportunities` collection after ingestion or RSS scrape.

## Troubleshooting

| Issue | Fix |
|-------|-----|
| 401 on ingest webhook | Verify `x-api-key` matches `INGEST_API_KEY` secret |
| RSS feeds empty in n8n | Check RSSHub availability; try self-hosted RSSHub |
| Functions deploy fails | Run `cd functions && npm run build` locally first |
| Firestore permission denied | Ensure user is authenticated; client cannot write opportunities directly |
| Gemini enrichment skipped | Set `GEMINI_API_KEY` secret; heuristic fallback still works |

# ScholarPath

**Your AI Opportunity Navigator** — a production-ready Flutter app that helps Ethiopian students discover scholarships, fellowships, internships, and other global opportunities matched to their profile.

**Live web app:** [https://opportunities-sites.web.app](https://opportunities-sites.web.app)

---

## Overview

ScholarPath aggregates verified opportunities from official RSS feeds, Telegram channels, LinkedIn, and manual admin entries. Students create a profile, upload a CV, and receive personalized match scores, deadline alerts, and an application tracker — all in a clean, professional dark-mode UI.

Built for **Android**, **iOS**, and **Web** with a shared Firebase backend.

---

## Features

| Feature | Description |
|--------|-------------|
| **Authentication** | Email/password sign-up and sign-in, password reset |
| **Onboarding** | Guided intro for new users |
| **Profile setup** | 3-step flow: academic info, preferences, CV upload |
| **Opportunity feed** | Live scholarships from Firestore with expiring-soon highlights |
| **Smart matching** | CV + profile-based match scores |
| **Search & filters** | Find opportunities by type, country, field, deadline |
| **Saved opportunities** | Bookmark and revisit listings |
| **Application tracker** | Track application status per opportunity |
| **Notifications** | In-app notification center (FCM-ready) |
| **Ethiopian focus** | Dedicated section for Ethiopia-relevant opportunities |
| **Admin seeding** | Auto-seeds verified opportunities when admin signs in |

---

## Tech Stack

### Frontend
- **Flutter** 3.x (Dart 3.3+)
- **Riverpod** — state management
- **GoRouter** — navigation & auth guards
- **Google Fonts (Inter)** — typography

### Backend (Firebase)
- **Firebase Auth** — user authentication
- **Cloud Firestore** — opportunities, profiles, saved items
- **Firebase Storage** — CV/resume uploads
- **Firebase Hosting** — web deployment
- **Cloud Functions** — RSS scraping, webhook ingestion, verification
- **Firebase Cloud Messaging** — push notifications
- **Firebase Analytics** — usage tracking

### Automation
- **n8n** workflow template for Telegram/LinkedIn ingestion (`n8n/`)
- **Cloud Functions** RSS scraper (OpportunityDesk, Scholars4Dev, AfterSchoolAfrica)

---

## Project Structure

```
lib/
├── core/                 # Theme, routes, constants, utilities
├── features/
│   ├── auth/             # Login, signup, forgot password
│   ├── onboarding/       # Splash & onboarding slides
│   ├── profile/          # Profile setup & user settings
│   ├── opportunities/    # Home, search, detail, saved, tracker
│   ├── notifications/    # Notification center
│   └── applications/     # Application tracker state
├── shared/widgets/       # Reusable UI (buttons, inputs, nav)
└── main.dart

functions/                # Firebase Cloud Functions (TypeScript)
firestore.rules           # Firestore security rules
storage.rules             # Storage security rules
n8n/                      # n8n ingestion workflow JSON
scripts/                  # Deploy & seed helpers
```

---

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.3+
- [Firebase CLI](https://firebase.google.com/docs/cli) (`npm install -g firebase-tools`)
- Node.js 20+ (for Cloud Functions)
- A Firebase project with Auth, Firestore, Storage, and Hosting enabled

---

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/Natiabay/opportunity_matcher_flutter_application.git
cd opportunity_matcher_flutter_application
```

### 2. Install Flutter dependencies

```bash
flutter pub get
```

### 3. Firebase configuration

This project uses Firebase project **`opportunities-sites`**.

Ensure these files are in place (download from [Firebase Console](https://console.firebase.google.com/) → Project Settings):

| Platform | File |
|----------|------|
| Android | `android/app/google-services.json` |
| iOS | `ios/Runner/GoogleService-Info.plist` |
| Web | Config in `lib/firebase_options.dart` (generated via FlutterFire CLI) |

To regenerate Firebase options:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=opportunities-sites
```

### 4. Install Node dependencies (Firebase CLI + Functions)

```bash
npm install
cd functions && npm install && cd ..
```

### 5. Run the app

```bash
# Web
flutter run -d chrome

# Android (device or emulator)
flutter run -d android

# iOS (macOS only)
flutter run -d ios
```

---

## Firebase Setup

### Firestore rules

Deploy security rules so opportunities are publicly readable and user data is protected:

```bash
firebase deploy --only firestore:rules
```

### Storage (required for CV upload)

1. Enable **Storage** in the Firebase Console.
2. Deploy rules:

```bash
firebase deploy --only storage
```

### Cloud Functions (requires Blaze plan)

```bash
cd functions
npm run build
cd ..
firebase functions:secrets:set INGEST_API_KEY
firebase functions:secrets:set GEMINI_API_KEY
firebase deploy --only functions
```

See [DEPLOYMENT.md](./DEPLOYMENT.md) for the full deployment guide, n8n webhook setup, and function URLs.

---

## Deploy Web App

```bash
flutter build web --release
firebase deploy --only hosting
```

Or use the helper script:

```bash
./scripts/deploy.sh
```

**Hosting URL:** https://opportunities-sites.web.app

On the free **Spark** plan you can deploy hosting and Firestore rules. Cloud Functions require upgrading to **Blaze**.

---

## Opportunity Data Sources

- RSS: OpportunityDesk, Scholars4Dev, AfterSchoolAfrica
- Telegram: `@opportunitiescircleofficial`, `@opcorners`, `@opportunity_alerts`
- LinkedIn scholarship pages
- Manual admin entries via Firestore

Admin email (`natiabay1221@gmail.com`) can auto-seed verified opportunities on first login when the collection is empty.

---

## Environment & Scripts

| Script | Purpose |
|--------|---------|
| `scripts/deploy.sh` | Build web + deploy to Firebase Hosting |
| `scripts/setup-env.sh` | Environment setup helper |
| `scripts/seed-opportunities.cjs` | Seed Firestore with sample opportunities (requires service account) |

---

## Security Notes

- Never commit `.env`, service account keys, or API secrets.
- `google-services.json` and `GoogleService-Info.plist` contain Firebase client config — restrict API keys in the Firebase Console.
- Rotate any tokens or keys that were shared publicly.

---

## Roadmap

- [ ] Deploy Cloud Functions on Blaze plan for automated ingestion
- [ ] Real-time FCM push notifications
- [ ] Full Firestore-backed notification history
- [ ] Google Sign-In on all platforms
- [ ] Amharic localization

---

## License

This project is proprietary. All rights reserved unless otherwise specified by the author.

---

## Author

**Natiabay** — [GitHub](https://github.com/Natiabay)

For questions or support: `natiabay1221@gmail.com`

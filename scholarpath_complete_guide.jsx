import { useState } from "react";

const TABS = ["📱 App Blueprint", "🎨 Grok AI Design Prompts", "⚡ Cursor Dev Prompt"];

const GROK_PROMPTS = [
  {
    screen: "1. Splash Screen",
    prompt: `High-fidelity Flutter mobile app splash screen mockup for "ScholarPath" — AI-powered scholarship finder for Ethiopian students. Deep navy blue background (#1A237E). Center: glowing golden torch icon fused with graduation cap and circuit-brain pattern, radiating teal light rays. Below icon: app name "ScholarPath" in bold white Playfair Display font (36px). Subtitle: "Your AI Opportunity Navigator" in light amber (#FFB300) italic font. Bottom: three thin horizontal bars in Ethiopian flag colors (green, yellow, red) as decorative accent. Teal circular loading spinner. White subtle star particle background. Professional edtech app, 390x844px, Material Design 3, dark theme, ultra-clean, premium feel.`
  },
  {
    screen: "2. Onboarding Screen 1 — Welcome",
    prompt: `High-fidelity Flutter mobile app onboarding screen 1 of 3. White background with navy blue (#1A237E) top section (40% height). Illustration: diverse Ethiopian students on laptops with floating scholarship/university icons (Harvard, Oxford, MIT logos subtly). Large headline: "Discover Your Dream Opportunity" in dark navy bold font (28px). Body text: "AI matches scholarships, fellowships, and internships to YOUR profile — automatically." in gray (16px). Bottom: navy "Get Started" button (full-width, rounded 16px), "Already have account? Sign In" link in teal. Three dot indicators (first active in amber). Progress: 1/3. 390x844px Flutter mockup, Material Design 3, modern, clean, airy layout.`
  },
  {
    screen: "3. Onboarding Screen 2 — AI Profile Match",
    prompt: `High-fidelity Flutter mobile onboarding screen 2 of 3. White background. Top: animated phone screen showing AI scanning a CV with green laser lines, matching percentages floating (92% match, 87% match). Headline: "Upload Your CV, We Do the Rest" in dark navy bold (28px). Body: "Our AI reads your resume and academic profile to find opportunities you actually qualify for" in gray. Feature list with teal checkmark icons: "Smart profile analysis", "Auto deadline tracking", "Real-time notifications". Bottom: amber "Continue" button. Three dot indicators (second active in amber). Clean Material Design 3, 390x844px Flutter mockup.`
  },
  {
    screen: "4. Onboarding Screen 3 — Notifications",
    prompt: `High-fidelity Flutter mobile onboarding screen 3 of 3. Gradient background: white to very light navy. Center illustration: phone showing push notification alerts with scholarship icons, clock/deadline reminder badges, Duolingo-style streak flames in amber. Headline: "Never Miss a Deadline" in dark navy bold (28px). Body: "Get reminders like clockwork — deadlines, new matches, and application tips delivered to you daily" in gray. Toggle switches shown: "New Opportunities", "Deadline Reminders", "Weekly Digest" — all ON in teal. Bottom: amber "Start Finding Opportunities →" button (full-width). Three dots (third active). 390x844px Flutter, Material Design 3.`
  },
  {
    screen: "5. Login / Sign Up Screen",
    prompt: `High-fidelity Flutter mobile login screen for "ScholarPath". Top: navy header with white "ScholarPath" logo and golden torch icon. White card body below. Two tabs: "Sign In" | "Sign Up" (teal underline on active). Sign In form: Email text field with envelope icon, Password text field with lock icon + eye toggle, amber "Forgot Password?" link. Navy "Sign In" button (full-width, rounded). Divider "or continue with". Google Sign In button (white with Google colors, border). Apple Sign In button (black). Bottom: "Don't have an account? Sign Up" in teal. Clean white background, subtle shadow on card, 390x844px Flutter, Material Design 3, professional.`
  },
  {
    screen: "6. Profile Setup — Step 1: Personal & Academic Info",
    prompt: `High-fidelity Flutter mobile multi-step profile setup screen. Top: navy header with white "Setup Profile" title, step indicator "Step 1 of 3" with amber progress bar (33% filled). White scrollable form body: profile photo circle with camera icon (teal upload button). Form fields with navy labels: Full Name (text field), Field of Study (dropdown: Engineering, Computer Science, Medicine, etc.), Current Degree Level (chips: Bachelor, Masters, PhD — Masters selected in navy), University/Institution (text field), GPA (slider 0-4.0), Current Year of Study. Bottom: amber "Next: Goals →" button. Clean Material Design 3, teal accent borders on active fields, 390x844px Flutter.`
  },
  {
    screen: "7. Profile Setup — Step 2: Goals & Preferences",
    prompt: `High-fidelity Flutter mobile profile setup screen step 2 of 3. Navy header "What Are You Looking For?". White body with multi-select opportunity type chips: "Masters Scholarship" (navy selected), "PhD Funding" (navy selected), "Fellowship" (navy selected), "Internship" (teal outline), "Summer Camp" (teal outline), "Research Position" (navy selected), "Conference Grant" (outline). Section: Preferred Countries (searchable chips): USA, UK, Germany, Canada, Australia, Netherlands, Sweden, etc. Section: Language proficiency sliders (English: B2, French: A1). Section: "Include Ethiopian Opportunities?" toggle (ON in teal). Bottom: amber "Next: Upload CV →" button. 390x844px Flutter, Material Design 3.`
  },
  {
    screen: "8. CV Upload Screen",
    prompt: `High-fidelity Flutter mobile CV upload screen. Navy header "Upload Your Resume". White body: large dashed border upload zone (rounded 16px, teal dashes) with upward cloud icon in teal (64px), text "Tap to upload your CV" (navy bold), "PDF or DOCX, max 5MB" (gray small). Below upload zone: AI analysis preview card (light teal background) showing "AI will extract: Name, Education, Skills, Experience, Publications" with small brain-AI icon in teal. Upload progress section (after selection): circular progress in amber (75%), "Analyzing your CV..." text, animated dot loading. Alternative: "Fill profile manually" teal text link. Bottom: amber "Complete Setup" button (disabled until CV uploaded, grayed). 390x844px, Material Design 3, Flutter mockup.`
  },
  {
    screen: "9. Home Dashboard",
    prompt: `High-fidelity Flutter mobile home dashboard for ScholarPath. Navy header with greeting "Good morning, Dawit 👋" (white text), profile avatar (top right), bell notification icon with amber badge (3). Below header: amber banner card "5 new matches for your profile!" with star icon and "View All →" link. Scrollable body: Section "🔥 Expiring Soon" — horizontal scroll of deadline cards (red countdown badge "3 days left", orange "7 days left"). Section "⭐ Best Matches for You" — vertical list of opportunity cards each showing: country flag, opportunity title (bold navy), university/organization, type badge (purple "Scholarship", teal "Fellowship"), deadline date, match score "94% match" in amber. Bottom navigation: Home (active, navy), Search, Saved (bookmark), Tracker, Profile icons. 390x844px Flutter, Material Design 3.`
  },
  {
    screen: "10. Opportunity Card Detail View",
    prompt: `High-fidelity Flutter mobile opportunity detail page. Expandable top image: university campus photo with navy gradient overlay. White back arrow, share icon, bookmark icon (amber filled = saved). Overlapping white card body: Type badge "Masters Scholarship" (purple chip), country flag + "United States" text. Title: "Fulbright Foreign Student Program 2025" in dark navy bold (24px). Row: Harvard University logo, "Full Funding", deadline chip "Closes Jan 15, 2026" (red). "AI Match Score: 92%" progress bar in amber. Tabbed sections: Overview | Requirements | Timeline | How to Apply. Requirements section showing: GPA ≥3.0 ✅, English Proficiency ✅, Masters Degree ✓, 2 Recommendation Letters. Bottom sticky: amber "Apply Now →" button + navy "Track Application" button. 390x844px Flutter, Material Design 3, rich detail.`
  },
  {
    screen: "11. Search & Filter Screen",
    prompt: `High-fidelity Flutter mobile search and filter screen. White top with navy "Search Opportunities" title. Search bar (full-width, rounded, search icon, teal border when active). Filter chips row (horizontal scroll): "All" (navy, active), "Scholarship", "Fellowship", "Internship", "Ethiopia", "USA", "UK", "Fully Funded". Filter bottom sheet visible (partial, 60% of screen): "Sort by" options (Deadline, Match Score, Newest), "Degree Level" multi-select (Masters selected), "Funding Type" (Full, Partial, Any), "Language" dropdown, "Location" map selector. Search results list below: 3 visible opportunity cards with country flags, titles, type badges, deadline chips, match percentages. Empty state for no results: teal magnifying glass illustration, "No matches found. Try different filters." 390x844px Flutter, Material Design 3.`
  },
  {
    screen: "12. Saved Opportunities Screen",
    prompt: `High-fidelity Flutter mobile saved/bookmarked opportunities screen. Navy header "Saved Opportunities" with count badge "12". Tab bar: "All" | "Active" (teal underline) | "Expired" (grayed). Sort dropdown (Deadline soonest). List of saved opportunity cards: each has golden bookmark icon (filled), opportunity title, organization, country flag, deadline countdown chip (red = urgent, orange = soon, green = plenty of time), type badge, quick actions: "Remove" (X icon) | "Share" | "Apply →". One card marked "EXPIRED" with gray overlay and "Deadline Passed" badge. Bottom: amber floating action button "+ Add Manual Opportunity". Empty state: bookmark illustration, "No saved opportunities yet". Bottom navigation visible. 390x844px Flutter, Material Design 3.`
  },
  {
    screen: "13. Application Tracker Screen",
    prompt: `High-fidelity Flutter mobile application tracker (Kanban-style). Navy header "Application Tracker". Horizontal scroll of status columns: "Researching" (gray, 3 cards), "Applied" (teal, 5 cards), "Interview" (amber, 2 cards), "Awaiting Result" (blue, 4 cards), "Accepted" (green ✓, 1 card), "Rejected" (red, 2 cards). Each card shows: opportunity thumbnail, title (2 lines), university, deadline or applied date, status badge. Amber "Accepted" celebration card with confetti icon at top. Timeline view toggle button (top right). Add button (navy FAB, "+"). Progress stats bar at top: "17 applications — 1 acceptance". Filter by status chips. 390x844px Flutter, Material Design 3, drag-and-drop indication.`
  },
  {
    screen: "14. Notifications & Reminders Screen",
    prompt: `High-fidelity Flutter mobile notifications screen. Navy header "Notifications" with "Mark all read" teal link. Segmented tabs: "All" | "Deadlines" | "New Matches" | "Tips". Notification list: 1) Amber bell icon — "Fulbright deadline in 3 days!" — "Don't forget to submit your application" — 2h ago (UNREAD, light yellow background). 2) Teal star icon — "8 new scholarships match your profile!" — 1 day ago. 3) Navy graduation icon — "DAAD application window opens tomorrow" — 2 days ago. 4) Green check icon — "You viewed Chevening Scholarship" — 3 days ago (READ, white). Duolingo-style streak reminder at top: amber flame "7-day search streak! Keep exploring opportunities 🔥". Settings gear link. Bottom navigation. 390x844px Flutter, Material Design 3.`
  },
  {
    screen: "15. Profile & Settings Screen",
    prompt: `High-fidelity Flutter mobile profile and settings screen. Navy gradient header with large profile avatar circle, name "Dawit Bekele" (white bold), tagline "AI Masters Student • Ethiopia" (amber). Stats row: "17 Applied", "124 Saved", "4 Countries". White scrollable body sections: "My Profile" section: Edit Profile, Academic Info, CV & Resume, Opportunity Preferences. "Notifications" section: toggles for New Matches (ON teal), Deadline Reminders (ON teal), Weekly Digest (ON), Email Notifications (OFF). "App Settings" section: Dark Mode toggle, Language (English/Amharic), Notification Frequency. "Account" section: Help & FAQ, About ScholarPath, Privacy Policy, Log Out (red). Bottom navigation visible. 390x844px Flutter, Material Design 3, clean sections with teal accent icons.`
  }
];

const CURSOR_PROMPT = `# ScholarPath — AI-Powered Scholarship & Opportunity Finder for Ethiopia
## Complete Flutter Development Specification for Cursor AI

---

## PROJECT OVERVIEW

Build "ScholarPath" — a production-ready Flutter application for Ethiopian students seeking international and local scholarships, fellowships, internships, summer camps, and academic opportunities. The app uses AI (Google Gemini) to match opportunities to user profiles and CVs, sends Duolingo-style notifications, and tracks application deadlines in real-time.

**Target Users:** Ethiopian degree, masters, and PhD students seeking opportunities globally and within Ethiopia.
**Platform:** Android (Play Store) + iOS ready
**Backend:** Firebase (Auth, Firestore, Storage, Cloud Functions, Cloud Messaging)
**State Management:** Riverpod (flutter_riverpod) with code generation
**Navigation:** GoRouter
**Architecture:** Feature-first Clean Architecture

---

## TECH STACK

- Flutter SDK: ^3.19.0
- Dart SDK: ^3.3.0
- State: flutter_riverpod ^2.5.1 + riverpod_annotation ^2.3.5
- Navigation: go_router ^13.2.0
- Firebase: firebase_core, firebase_auth, cloud_firestore, firebase_storage, firebase_messaging, firebase_analytics
- HTTP: dio ^5.4.3
- Models: freezed ^2.5.2 + json_serializable ^6.8.0
- Local Storage: hive_flutter ^1.1.0 + shared_preferences ^2.2.3
- Notifications: flutter_local_notifications ^17.1.2 + timezone ^0.9.3
- UI: flutter_animate ^4.5.0, shimmer ^3.0.0, lottie ^3.1.0, cached_network_image ^3.3.1
- Files: file_picker ^8.0.3, flutter_pdfview ^1.3.2
- Utils: intl ^0.19.0, url_launcher ^6.2.6, share_plus ^9.0.0, connectivity_plus ^6.0.3
- Auth extras: google_sign_in ^6.2.1
- Permissions: permission_handler ^11.3.1

---

## pubspec.yaml — COMPLETE FILE

\`\`\`yaml
name: scholarpath
description: AI-powered scholarship and opportunity finder for Ethiopian students
publish_to: none
version: 1.0.0+1

environment:
  sdk: '>=3.3.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # State Management
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # Navigation
  go_router: ^13.2.0

  # Firebase
  firebase_core: ^2.27.1
  firebase_auth: ^4.19.4
  cloud_firestore: ^4.17.2
  firebase_storage: ^11.7.4
  firebase_messaging: ^14.9.2
  firebase_analytics: ^10.10.4
  cloud_functions: ^4.6.8

  # HTTP
  dio: ^5.4.3
  pretty_dio_logger: ^1.4.0

  # Models
  freezed_annotation: ^2.4.1
  json_annotation: ^4.9.0

  # Local Storage
  hive_flutter: ^1.1.0
  shared_preferences: ^2.2.3

  # UI
  flutter_animate: ^4.5.0
  shimmer: ^3.0.0
  lottie: ^3.1.0
  cached_network_image: ^3.3.1
  flutter_svg: ^2.0.10+1
  percent_indicator: ^4.2.3
  flutter_staggered_animations: ^1.1.1
  country_flags: ^3.0.0

  # Files & CV
  file_picker: ^8.0.3
  flutter_pdfview: ^1.3.2
  image_picker: ^1.0.7

  # Notifications
  flutter_local_notifications: ^17.1.2
  timezone: ^0.9.3

  # Utils
  intl: ^0.19.0
  url_launcher: ^6.2.6
  share_plus: ^9.0.0
  connectivity_plus: ^6.0.3
  permission_handler: ^11.3.1
  equatable: ^2.0.5
  logger: ^2.3.0
  package_info_plus: ^8.0.0

  # Google Auth
  google_sign_in: ^6.2.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  build_runner: ^2.4.9
  riverpod_generator: ^2.4.0
  freezed: ^2.5.2
  json_serializable: ^6.8.0
  hive_generator: ^2.0.1
\`\`\`

---

## PROJECT FOLDER STRUCTURE — CREATE EXACTLY THIS

\`\`\`
lib/
├── main.dart
├── firebase_options.dart
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   ├── app_spacing.dart
│   │   └── app_constants.dart
│   ├── routes/
│   │   └── app_router.dart
│   ├── theme/
│   │   └── app_theme.dart
│   ├── errors/
│   │   └── app_exception.dart
│   ├── network/
│   │   └── dio_client.dart
│   └── utils/
│       ├── date_utils.dart
│       ├── validators.dart
│       └── notification_service.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/auth_remote_datasource.dart
│   │   │   └── repositories/auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/user_entity.dart
│   │   │   ├── repositories/auth_repository.dart
│   │   │   └── usecases/
│   │   │       ├── sign_in_usecase.dart
│   │   │       ├── sign_up_usecase.dart
│   │   │       └── google_sign_in_usecase.dart
│   │   └── presentation/
│   │       ├── providers/auth_provider.dart
│   │       ├── pages/login_page.dart
│   │       ├── pages/signup_page.dart
│   │       └── pages/forgot_password_page.dart
│   ├── onboarding/
│   │   └── presentation/
│   │       ├── pages/onboarding_page.dart
│   │       └── widgets/onboarding_slide.dart
│   ├── profile/
│   │   ├── data/
│   │   │   ├── datasources/profile_remote_datasource.dart
│   │   │   └── repositories/profile_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/user_profile.dart
│   │   │   ├── repositories/profile_repository.dart
│   │   │   └── usecases/
│   │   │       ├── save_profile_usecase.dart
│   │   │       └── upload_cv_usecase.dart
│   │   └── presentation/
│   │       ├── providers/profile_provider.dart
│   │       ├── pages/
│   │       │   ├── profile_setup_step1_page.dart
│   │       │   ├── profile_setup_step2_page.dart
│   │       │   ├── profile_setup_step3_page.dart
│   │       │   ├── cv_upload_page.dart
│   │       │   └── profile_view_page.dart
│   │       └── widgets/
│   │           ├── step_indicator.dart
│   │           └── preference_chip.dart
│   ├── opportunities/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── opportunity_remote_datasource.dart
│   │   │   │   └── opportunity_local_datasource.dart
│   │   │   ├── models/opportunity_model.dart
│   │   │   └── repositories/opportunity_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/opportunity.dart
│   │   │   ├── repositories/opportunity_repository.dart
│   │   │   └── usecases/
│   │   │       ├── get_matched_opportunities.dart
│   │   │       ├── search_opportunities.dart
│   │   │       ├── save_opportunity.dart
│   │   │       └── track_application.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   ├── opportunities_provider.dart
│   │       │   └── search_provider.dart
│   │       ├── pages/
│   │       │   ├── home_page.dart
│   │       │   ├── opportunities_list_page.dart
│   │       │   ├── opportunity_detail_page.dart
│   │       │   ├── search_page.dart
│   │       │   ├── saved_opportunities_page.dart
│   │       │   └── application_tracker_page.dart
│   │       └── widgets/
│   │           ├── opportunity_card.dart
│   │           ├── opportunity_card_compact.dart
│   │           ├── deadline_chip.dart
│   │           ├── match_score_badge.dart
│   │           ├── opportunity_type_badge.dart
│   │           ├── filter_bottom_sheet.dart
│   │           ├── expiring_banner.dart
│   │           └── tracker_kanban_card.dart
│   └── notifications/
│       └── presentation/
│           ├── providers/notification_provider.dart
│           └── pages/notifications_page.dart
└── shared/
    ├── widgets/
    │   ├── sp_button.dart
    │   ├── sp_text_field.dart
    │   ├── sp_loading.dart
    │   ├── sp_empty_state.dart
    │   ├── sp_bottom_nav.dart
    │   └── streak_banner.dart
    └── providers/
        └── connectivity_provider.dart
\`\`\`

---

## STEP 1: FIREBASE SETUP

1. Create Firebase project named "scholarpath-prod" at console.firebase.google.com
2. Enable these Firebase services:
   - Authentication (Email/Password + Google Sign-In)
   - Cloud Firestore (production mode)
   - Firebase Storage
   - Cloud Messaging (FCM)
   - Cloud Functions (Blaze plan needed for external API calls)
   - Firebase Analytics
3. Run: \`flutterfire configure\` to generate firebase_options.dart
4. Add google-services.json to android/app/
5. Add GoogleService-Info.plist to ios/Runner/

### Firestore Database Structure

\`\`\`
/users/{userId}/
  - uid: string
  - email: string
  - displayName: string
  - photoUrl: string
  - createdAt: timestamp
  - profileComplete: bool
  - cvUrl: string
  - cvParsedData: map
  - profile: {
      fullName, fieldOfStudy, currentDegree, university,
      gpa, yearOfStudy, country: "Ethiopia",
      bio, linkedinUrl, publicationsCount
    }
  - preferences: {
      opportunityTypes: [string],  // scholarship, fellowship, internship, summerCamp
      preferredCountries: [string],
      degreeTargets: [string],     // masters, phd, postdoc
      fundingTypes: [string],      // full, partial, any
      languages: {english: B2, french: A1},
      includeEthiopian: true
    }
  - stats: { totalApplied, totalSaved, streakDays, lastActive }

/opportunities/{opportunityId}/
  - id: string
  - title: string
  - organization: string
  - country: string
  - countryCode: string
  - type: string  // scholarship|fellowship|internship|summerCamp|conference|research
  - fundingType: string  // full|partial|stipend|none
  - degreeLevel: [string]  // [bachelors, masters, phd]
  - description: string
  - requirements: [string]
  - benefits: [string]
  - deadline: timestamp
  - applicationUrl: string
  - sourceUrl: string
  - logoUrl: string
  - coverImageUrl: string
  - isActive: bool
  - isEthiopian: bool
  - tags: [string]
  - createdAt: timestamp
  - updatedAt: timestamp
  - viewCount: int

/users/{userId}/saved_opportunities/{opportunityId}/
  - opportunityId: string
  - savedAt: timestamp
  - notes: string

/users/{userId}/applications/{applicationId}/
  - opportunityId: string
  - opportunityTitle: string
  - status: string  // researching|applied|interview|awaiting|accepted|rejected
  - appliedDate: timestamp
  - deadlineDate: timestamp
  - notes: string
  - updatedAt: timestamp

/users/{userId}/notifications/{notificationId}/
  - title: string
  - body: string
  - type: string  // match|deadline|reminder|tip
  - opportunityId: string (optional)
  - isRead: bool
  - createdAt: timestamp
\`\`\`

---

## STEP 2: APP COLORS — lib/core/constants/app_colors.dart

\`\`\`dart
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Brand - Deep Navy
  static const Color primary = Color(0xFF1A237E);
  static const Color primaryLight = Color(0xFF3949AB);
  static const Color primaryDark = Color(0xFF0D1457);
  static const Color primaryContainer = Color(0xFFE8EAF6);

  // Accent - Ethiopian Gold
  static const Color accent = Color(0xFFFFB300);
  static const Color accentLight = Color(0xFFFFE082);
  static const Color accentDark = Color(0xFFFF8F00);

  // Secondary - Teal
  static const Color secondary = Color(0xFF00ACC1);
  static const Color secondaryLight = Color(0xFFE0F7FA);
  static const Color secondaryDark = Color(0xFF00838F);

  // Status
  static const Color success = Color(0xFF43A047);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFFB8C00);
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color error = Color(0xFFE53935);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF1E88E5);
  static const Color infoLight = Color(0xFFE3F2FD);

  // Opportunity Type Colors
  static const Color typeScholarship = Color(0xFF7B1FA2);
  static const Color typeScholarshipLight = Color(0xFFF3E5F5);
  static const Color typeFellowship = Color(0xFF00897B);
  static const Color typeFellowshipLight = Color(0xFFE0F2F1);
  static const Color typeInternship = Color(0xFF1565C0);
  static const Color typeInternshipLight = Color(0xFFE3F2FD);
  static const Color typeSummerCamp = Color(0xFFE65100);
  static const Color typeSummerCampLight = Color(0xFFFBE9E7);
  static const Color typeConference = Color(0xFF558B2F);
  static const Color typeConferenceLight = Color(0xFFF1F8E9);
  static const Color typeResearch = Color(0xFF4527A0);
  static const Color typeResearchLight = Color(0xFFEDE7F6);

  // Deadline Urgency
  static const Color urgentDeadline = Color(0xFFE53935);   // < 7 days
  static const Color soonDeadline = Color(0xFFFB8C00);     // 7-30 days
  static const Color safeDeadline = Color(0xFF43A047);     // > 30 days

  // Neutral
  static const Color background = Color(0xFFF8FAFE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F3F9);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color divider = Color(0xFFEEEEEE);
  static const Color border = Color(0xFFE0E0E0);
  static const Color shadow = Color(0x1A1A237E);

  // Ethiopian Colors
  static const Color ethiopianGreen = Color(0xFF2E7D32);
  static const Color ethiopianYellow = Color(0xFFFDD835);
  static const Color ethiopianRed = Color(0xFFC62828);
}
\`\`\`

---

## STEP 3: TYPOGRAPHY — lib/core/constants/app_text_styles.dart

\`\`\`dart
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Display
  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 32, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, height: 1.2,
  );
  static const TextStyle displayMedium = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 28, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, height: 1.3,
  );

  // Headlines
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 24, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 20, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 18, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Title
  static const TextStyle titleLarge = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 16, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const TextStyle titleMedium = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14, fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  // Body
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 16, fontWeight: FontWeight.w400,
    color: AppColors.textPrimary, height: 1.6,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, height: 1.5,
  );
  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // Label
  static const TextStyle labelLarge = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14, fontWeight: FontWeight.w500,
    color: AppColors.textPrimary, letterSpacing: 0.1,
  );
  static const TextStyle labelMedium = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12, fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
  );
  static const TextStyle labelSmall = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 11, fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
  );
}
\`\`\`

Add Poppins to pubspec.yaml under flutter: fonts: section (download from Google Fonts or use google_fonts package).

---

## STEP 4: THEME — lib/core/theme/app_theme.dart

\`\`\`dart
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      tertiary: AppColors.accent,
      background: AppColors.background,
      surface: AppColors.surface,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Poppins', fontSize: 18,
        fontWeight: FontWeight.w600, color: Colors.white,
      ),
    ),
    cardTheme: CardTheme(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600,
        ),
        minimumSize: const Size(double.infinity, 52),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600,
        ),
        minimumSize: const Size(double.infinity, 52),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.secondary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(
        color: AppColors.textHint, fontFamily: 'Poppins', fontSize: 14,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surfaceVariant,
      selectedColor: AppColors.primary,
      labelStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textHint,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
  );
}
\`\`\`

---

## STEP 5: NAVIGATION — lib/core/routes/app_router.dart

\`\`\`dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isAuthenticated = authState.valueOrNull != null;
      final isOnAuthPage = state.matchedLocation.startsWith('/auth');
      final isOnSplash = state.matchedLocation == '/splash';
      final isOnboarding = state.matchedLocation.startsWith('/onboarding');

      if (isOnSplash) return null;
      if (!isAuthenticated && !isOnAuthPage && !isOnboarding) return '/auth/login';
      if (isAuthenticated && isOnAuthPage) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/auth',
        redirect: (_, __) => '/auth/login',
        routes: [
          GoRoute(path: 'login', builder: (_, __) => const LoginPage()),
          GoRoute(path: 'signup', builder: (_, __) => const SignupPage()),
          GoRoute(path: 'forgot-password', builder: (_, __) => const ForgotPasswordPage()),
        ],
      ),
      GoRoute(
        path: '/profile-setup',
        routes: [
          GoRoute(path: 'step1', builder: (_, __) => const ProfileSetupStep1Page()),
          GoRoute(path: 'step2', builder: (_, __) => const ProfileSetupStep2Page()),
          GoRoute(path: 'step3', builder: (_, __) => const ProfileSetupStep3Page()),
          GoRoute(path: 'cv-upload', builder: (_, __) => const CvUploadPage()),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => ScaffoldWithBottomNav(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomePage()),
          GoRoute(
            path: '/opportunities',
            builder: (_, __) => const OpportunitiesListPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => OpportunityDetailPage(id: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(path: '/search', builder: (_, __) => const SearchPage()),
          GoRoute(path: '/saved', builder: (_, __) => const SavedOpportunitiesPage()),
          GoRoute(path: '/tracker', builder: (_, __) => const ApplicationTrackerPage()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileViewPage()),
          GoRoute(path: '/notifications', builder: (_, __) => const NotificationsPage()),
        ],
      ),
    ],
  );
});
\`\`\`

---

## STEP 6: OPPORTUNITY ENTITY — lib/features/opportunities/domain/entities/opportunity.dart

\`\`\`dart
import 'package:freezed_annotation/freezed_annotation.dart';
part 'opportunity.freezed.dart';

enum OpportunityType { scholarship, fellowship, internship, summerCamp, conference, research }
enum FundingType { full, partial, stipend, none }
enum DeadlineUrgency { urgent, soon, safe, closed }

@freezed
class Opportunity with _\$Opportunity {
  const factory Opportunity({
    required String id,
    required String title,
    required String organization,
    required String country,
    required String countryCode,
    required OpportunityType type,
    required FundingType fundingType,
    required List<String> degreeLevel,
    required String description,
    required List<String> requirements,
    required List<String> benefits,
    required DateTime deadline,
    required String applicationUrl,
    required String sourceUrl,
    String? logoUrl,
    String? coverImageUrl,
    @Default(true) bool isActive,
    @Default(false) bool isEthiopian,
    @Default([]) List<String> tags,
    required DateTime createdAt,
    double? matchScore,
    @Default(0) int viewCount,
  }) = _Opportunity;

  const Opportunity._();

  DeadlineUrgency get deadlineUrgency {
    final daysLeft = deadline.difference(DateTime.now()).inDays;
    if (daysLeft < 0) return DeadlineUrgency.closed;
    if (daysLeft <= 7) return DeadlineUrgency.urgent;
    if (daysLeft <= 30) return DeadlineUrgency.soon;
    return DeadlineUrgency.safe;
  }

  int get daysUntilDeadline => deadline.difference(DateTime.now()).inDays;
  
  String get deadlineLabel {
    final days = daysUntilDeadline;
    if (days < 0) return 'Closed';
    if (days == 0) return 'Today!';
    if (days == 1) return '1 day left';
    if (days < 7) return '\$days days left';
    if (days < 30) return '\${(days / 7).floor()} weeks left';
    return '\${(days / 30).floor()} months left';
  }
}
\`\`\`

---

## STEP 7: HOME PAGE — lib/features/opportunities/presentation/pages/home_page.dart

Build the home page with:
1. Navy gradient header with personalized greeting, avatar, notification bell with badge
2. "Streak Banner" widget — shows daily usage streak (Duolingo style) with flame emoji and navy/amber colors
3. "Expiring Soon" horizontal carousel — shows opportunities with red/orange deadline chips
4. "AI Matched for You" section — vertical list of OpportunityCard widgets with match score
5. "Explore Categories" — horizontal scroll of category chips (Scholarship, Fellowship, Internship, etc.)
6. "Ethiopian Opportunities" section — opportunities tagged isEthiopian: true
7. Pull-to-refresh functionality
8. Shimmer loading state while data loads
9. Empty state with illustration and call-to-action

The home page uses StreamProvider from Riverpod to listen to real-time Firestore updates.

---

## STEP 8: OPPORTUNITY CARD WIDGET — lib/features/opportunities/presentation/widgets/opportunity_card.dart

\`\`\`dart
// Build a beautiful card with:
// - Country flag (using country_flags package)
// - Organization logo (CachedNetworkImage with placeholder)
// - Opportunity title (2 lines max, bold navy)
// - Organization name (gray, 1 line)
// - Row: OpportunityTypeBadge + FundingBadge
// - Row: DeadlineChip + MatchScoreBadge (if matchScore != null)
// - Bookmark icon button (top-right, amber when saved)
// - Tap opens OpportunityDetailPage with hero animation

class OpportunityCard extends ConsumerWidget {
  final Opportunity opportunity;
  final bool isCompact;
  
  // DeadlineChip colors:
  // - urgent (< 7 days): red background, white text, pulsing animation
  // - soon (7-30 days): orange background, white text
  // - safe (> 30 days): green background, white text
  
  // MatchScoreBadge: amber background "92% match" text
  
  // OpportunityTypeBadge colors per type:
  // - scholarship: purple background
  // - fellowship: teal background
  // - internship: blue background
  // - summerCamp: orange background
  // - conference: green background
  // - research: deep purple background
}
\`\`\`

---

## STEP 9: FIREBASE CLOUD FUNCTIONS — functions/src/index.ts

Create these Cloud Functions for the backend intelligence:

\`\`\`typescript
// 1. SCHEDULED OPPORTUNITY SCRAPER (every 6 hours)
// Scrapes these FREE RSS feeds and APIs:
// - https://opportunitydesk.org/feed/ (RSS)
// - https://www.scholars4dev.com/feed/ (RSS)
// - https://www.afterschoolafrica.com/feed/ (RSS)
// - https://www.opportunitiesforafricans.com/feed/ (RSS)
// - https://www.fulbrightonline.org (Google Custom Search)
// - https://www.chevening.org (Google Custom Search)
// - https://www.daad.de/en/ (Google Custom Search)
// Uses xml2js to parse RSS feeds
// Uses Google Custom Search API (100 req/day free)
// Stores to Firestore /opportunities collection
// Removes opportunities where deadline < now (marks isActive: false)

export const scrapeOpportunities = functions.pubsub
  .schedule('every 6 hours').onRun(async (context) => {
    // 1. Fetch RSS feeds
    // 2. Parse with xml2js
    // 3. Extract: title, description, link, pubDate
    // 4. Use Gemini AI to extract: deadline, country, type, requirements
    // 5. Check if opportunity already exists (by sourceUrl)
    // 6. Save new ones to Firestore
    // 7. Mark expired ones as isActive: false
  });

// 2. AI OPPORTUNITY MATCHER (triggered when user profile updates)
// Uses Google Gemini API (free tier: gemini-1.5-flash)
// Matches opportunities to user profile
// Updates match scores in user's personalized feed
export const matchOpportunitiesToUser = functions.firestore
  .document('users/{userId}')
  .onUpdate(async (change, context) => {
    const userProfile = change.after.data();
    // Get top 100 active opportunities
    // Call Gemini API to score each opportunity against profile
    // Store scored opportunities to users/{userId}/matched_opportunities
    // Send FCM notification if new high matches found
  });

// 3. DEADLINE REMINDER NOTIFICATIONS (daily at 9 AM)
// Checks all users' tracked applications
// Sends FCM reminders for deadlines in 1, 3, 7, 14 days
export const sendDeadlineReminders = functions.pubsub
  .schedule('0 9 * * *').timeZone('Africa/Addis_Ababa').onRun(async () => {
    // For each user with FCM token
    // Check their saved + tracked opportunities
    // Find ones with deadline in 1, 3, 7, 14 days
    // Send targeted FCM notification with deadline info
  });

// 4. STREAK TRACKER (daily)
// Updates user streak if they opened app today
// Sends "don't break your streak" notification if no activity

// 5. GEMINI AI ENDPOINT (callable function)
// Accepts: userProfile + opportunityList
// Returns: ranked opportunities with match scores + reasons
export const rankOpportunitiesForUser = functions.https.onCall(
  async (data, context) => {
    const { userProfile, opportunities } = data;
    // Build Gemini prompt with user profile
    // Ask Gemini to score and rank opportunities 0-100
    // Return scored list
  }
);
\`\`\`

---

## STEP 10: API INTEGRATIONS

### Google Gemini API (Free Tier - gemini-1.5-flash)
Use for:
1. Parsing CV/resume text to extract structured data
2. Matching user profile to opportunities (scoring)
3. Extracting deadline/requirements from scraped content
4. Generating personalized "why this matches you" explanations

\`\`\`dart
// lib/core/network/gemini_service.dart
class GeminiService {
  static const _baseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static const _model = 'gemini-1.5-flash';
  
  Future<Map<String, dynamic>> parseCvText(String cvText) async {
    final prompt = """
    Extract from this CV/Resume text and return ONLY valid JSON:
    {
      "fullName": string,
      "email": string,
      "fieldOfStudy": string,
      "currentDegree": "bachelors|masters|phd",
      "university": string,
      "gpa": number or null,
      "skills": [string],
      "languages": [{"language": string, "level": string}],
      "publications": number,
      "workExperience": [{"title": string, "organization": string, "duration": string}],
      "education": [{"degree": string, "institution": string, "year": number}]
    }
    CV Text: \$cvText
    """;
    // Call Gemini API and parse JSON response
  }

  Future<List<Map<String, dynamic>>> matchOpportunities(
    Map<String, dynamic> userProfile,
    List<Map<String, dynamic>> opportunities,
  ) async {
    final prompt = """
    Given this student profile and opportunities, return ONLY valid JSON array.
    Score each opportunity 0-100 for match quality. Include brief reason.
    
    STUDENT PROFILE: \${jsonEncode(userProfile)}
    OPPORTUNITIES: \${jsonEncode(opportunities)}
    
    Return format:
    [{"id": string, "score": number, "reason": string}]
    """;
    // Call Gemini and return scored opportunities
  }
}
\`\`\`

### Google Custom Search API (100 free queries/day)
\`\`\`dart
// lib/core/network/search_service.dart
class ScholarshipSearchService {
  // Search for scholarships using Google Custom Search
  // Create a Custom Search Engine at cse.google.com
  // Configure to search: fulbright.org, chevening.org, daad.de, 
  //   scholars4dev.com, opportunitydesk.org, opportunitiesforafricans.com
  
  Future<List<SearchResult>> searchScholarships(String query) async {
    final url = 'https://www.googleapis.com/customsearch/v1'
        '?key=\$GOOGLE_CSE_KEY'
        '&cx=\$GOOGLE_CSE_ID'
        '&q=\${Uri.encodeComponent(query)}'
        '&num=10';
    // Fetch and parse results
  }
}
\`\`\`

### RSS Feed Parser (Free)
\`\`\`dart
// lib/core/network/rss_service.dart
// Use webfeed package or custom XML parser
// Sources to parse:
// - https://opportunitydesk.org/feed/
// - https://www.scholars4dev.com/feed/
// - https://www.afterschoolafrica.com/feed/
// - https://www.opportunitiesforafricans.com/feed/
// - https://allafrica.com/rss/africa/education.xml
// Parse each feed item, extract title, description, link, pubDate
// Use Gemini to extract structured data from description
\`\`\`

---

## STEP 11: NOTIFICATION SYSTEM

### FCM Setup (Firebase Cloud Messaging)
\`\`\`dart
// lib/core/utils/notification_service.dart
class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    // Request permissions
    await _messaging.requestPermission(
      alert: true, badge: true, sound: true,
    );

    // Get FCM token and save to Firestore
    final token = await _messaging.getToken();
    // Save token to users/{userId}/fcmToken

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((message) {
      showLocalNotification(message);
    });

    // Handle background/terminated message taps
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      // Navigate to relevant screen
    });

    // Setup local notifications
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _localNotifications.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );
  }

  // Schedule daily reminder (Duolingo-style)
  Future<void> scheduleDailyReminder(TimeOfDay time) async {
    final tzTime = tz.TZDateTime.now(tz.local).add(const Duration(days: 1));
    await _localNotifications.zonedSchedule(
      1,
      '🎓 New opportunities are waiting!',
      'Check your personalized matches today',
      tzTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder', 'Daily Reminder',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFF1A237E),
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Deadline reminder categories:
  // - "⚡ Urgent: Fulbright closes in 3 days!"
  // - "📅 Reminder: Chevening deadline in 1 week"
  // - "🆕 8 new opportunities matched your profile!"
  // - "🔥 Don't break your streak! You've been searching for 7 days"
}
\`\`\`

---

## STEP 12: PROFILE SETUP FLOW

Build a 3-step profile setup with animated progress indicator:

**Step 1 — Personal & Academic Info:**
- Profile photo picker
- Full name (text field)
- Field of study (searchable dropdown)
- Current degree level (segmented button: Bachelor/Masters/PhD)
- University name (text field with suggestions)
- GPA input (optional)
- Year of study

**Step 2 — Goals & Preferences:**
- Multi-select opportunity types (chips)
- Target degree level (for scholarships)
- Preferred countries (multi-select with flags)
- Language proficiency (add languages + CEFR level)
- "Include Ethiopian opportunities" toggle
- Funding type preference

**Step 3 — CV Upload:**
- Large drag-drop upload zone (dashed border, teal)
- Support PDF and DOCX
- Upload to Firebase Storage at users/{userId}/cv/{filename}
- Call Gemini API to parse CV after upload
- Show parsed data preview for confirmation
- Option to fill manually

All steps use Riverpod StateNotifierProvider for form state.
Validated with formz or manual validation.
Save to Firestore on completion.
Trigger matchOpportunitiesToUser Cloud Function after save.

---

## STEP 13: APPLICATION TRACKER

Kanban board with these status columns:
\`\`\`
Researching → Applied → Interview → Awaiting Result → Accepted / Rejected
\`\`\`

Features:
- Drag-and-drop cards between columns (use flutter_draggable or LongPressDraggable)
- Each card: opportunity thumbnail, title, university, deadline date, notes button
- Filter by: All, Active, Completed
- Timeline view toggle (horizontal list)
- Application stats: total applied, acceptance rate, countries applied to
- Celebration animation (Lottie confetti) when status set to "Accepted"
- Add manual applications (not just tracked from app)
- Export summary as PDF

---

## STEP 14: SEARCH & FILTER

\`\`\`dart
// SearchPage features:
// - Real-time search with debounce (500ms using Riverpod)
// - Filter chips: All, Scholarship, Fellowship, Internship, Ethiopia
// - Sort: Best Match, Deadline Soonest, Newest, Alphabet
// - Advanced filter bottom sheet:
//   - Degree level (checkboxes)
//   - Funding type (radio)
//   - Country (multi-select search)
//   - Language requirement
//   - Deadline range (date range picker)
// - Search history (last 10 searches, stored in Hive)
// - "Trending" searches section
// - Empty state with helpful suggestions
\`\`\`

---

## STEP 15: ONBOARDING

3 slides with PageView, smooth page indicators:
1. "Discover Your Dream Opportunity" — animated illustration of students + opportunity icons
2. "Your Profile, Our AI" — animated CV scanning visualization  
3. "Never Miss a Deadline" — animated notification bell with streak counter

Use flutter_animate for entrance animations on each slide:
- Fade in + slide up for images
- Typewriter effect for headlines
- Staggered entrance for bullet points

Skip button top-right, Next/Previous arrows, amber CTA button, dot indicator.

---

## STEP 16: STREAKS & GAMIFICATION (Duolingo-Inspired)

\`\`\`dart
// StreakBanner widget on home screen
// Shows: flame emoji, "X day streak!", motivational message
// Streak logic in Cloud Function:
// - Increment streak on daily app open
// - Reset to 0 if user misses a day
// - Send "streak at risk" notification at 8 PM if no activity

// Achievement badges:
// - "First Application" — applied to first opportunity
// - "On Fire" — 7-day streak
// - "Explorer" — viewed 50 opportunities
// - "Scholar" — saved 10 opportunities
// - "International" — applied to opportunities in 3 countries

// Show badges on profile page with locked/unlocked states
\`\`\`

---

## STEP 17: MAIN.DART

\`\`\`dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'firebase_options.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/notification_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  tz.initializeTimeZones();
  
  runApp(const ProviderScope(child: ScholarPathApp()));
}

class ScholarPathApp extends ConsumerWidget {
  const ScholarPathApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'ScholarPath',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
\`\`\`

---

## STEP 18: PLAY STORE DEPLOYMENT CHECKLIST

### Android Setup
1. Update android/app/build.gradle:
   - applicationId: "com.yourname.scholarpath"
   - minSdkVersion: 21
   - targetSdkVersion: 34
   - compileSdkVersion: 34
   - versionCode: 1, versionName: "1.0.0"

2. Add to AndroidManifest.xml:
   - INTERNET permission
   - POST_NOTIFICATIONS permission
   - RECEIVE_BOOT_COMPLETED permission (for scheduled notifications)
   - READ_EXTERNAL_STORAGE permission (for CV picker)

3. Generate release keystore:
   \`keytool -genkey -v -keystore scholarpath-release.keystore -alias scholarpath -keyalg RSA -keysize 2048 -validity 10000\`

4. Configure key.properties file (DO NOT commit to git)

5. Update build.gradle for release signing

6. Build release APK:
   \`flutter build appbundle --release\`

### Play Store Setup
1. Create Google Play Developer account ($25 one-time fee)
2. Create new app: "ScholarPath - AI Scholarship Finder"
3. App category: Education
4. Content rating: Everyone
5. Required assets:
   - App icon: 512x512 PNG (no alpha)
   - Feature graphic: 1024x500 PNG
   - Screenshots: minimum 2, phone screenshots 16:9 or 9:16
   - Short description (80 chars): "AI-powered scholarship & opportunity finder for Ethiopian students"
   - Full description: highlight AI matching, deadline tracking, notifications
6. Privacy Policy URL (required — create at privacypolicygenerator.info)
7. Upload AAB (Android App Bundle)
8. Set pricing: Free
9. Select countries: All countries (especially Ethiopia, USA, UK, Germany, etc.)
10. Submit for review

### Environment Variables (Store in Firebase Remote Config or .env)
- GEMINI_API_KEY (Google AI Studio - free)
- GOOGLE_CSE_KEY (Google Cloud Console)
- GOOGLE_CSE_ID (Custom Search Engine ID)
- FIREBASE_WEB_API_KEY (from Firebase Console)

---

## STEP 19: FREE API KEYS TO GET

1. **Google Gemini API** — aistudio.google.com — Free tier: 15 RPM, 1M tokens/day
2. **Google Custom Search API** — console.cloud.google.com — Free: 100 queries/day
3. **Firebase** — console.firebase.google.com — Free Spark plan (upgrade to Blaze for Cloud Functions with external calls)
4. **No other paid APIs needed** — RSS feeds are completely free

---

## STEP 20: STATE MANAGEMENT PATTERN (Riverpod)

\`\`\`dart
// Example: Opportunities Provider
@riverpod
class OpportunitiesNotifier extends _\$OpportunitiesNotifier {
  @override
  Future<List<Opportunity>> build() => _fetchOpportunities();

  Future<List<Opportunity>> _fetchOpportunities() async {
    final repo = ref.read(opportunityRepositoryProvider);
    final userProfile = ref.read(userProfileProvider).value;
    return repo.getMatchedOpportunities(userProfile);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_fetchOpportunities);
  }
}

// Usage in widget:
final opportunitiesAsync = ref.watch(opportunitiesNotifierProvider);
opportunitiesAsync.when(
  data: (opportunities) => ListView.builder(...),
  loading: () => ShimmerList(),
  error: (e, st) => ErrorWidget(e),
);
\`\`\`

---

## KEY IMPLEMENTATION NOTES

1. Always show shimmer loading (shimmer package) while data loads
2. Implement offline support with Hive caching — cache last fetched opportunities locally
3. Use CachedNetworkImage for all images with placeholder and error widgets
4. Implement proper error handling throughout — show user-friendly error messages
5. Add Firebase Analytics events: opportunity_viewed, opportunity_saved, application_tracked, search_performed
6. Use flutter_animate for all UI animations — entrance, transitions, micro-interactions
7. Support both English and Amharic (add localization with flutter_localizations + intl)
8. Implement proper loading states everywhere — no blank screens
9. Test on low-end Android devices (target Ethiopian market hardware)
10. App name in Amharic: "ስኮላርፓዝ" — display in settings

---

## RSS FEEDS TO SCRAPE (All Free)

Parse these in Cloud Functions every 6 hours:
- opportunitydesk.org/feed
- scholars4dev.com/feed
- afterschoolafrica.com/feed
- opportunitiesforafricans.com/feed
- allafrica.com/rss/africa/education.xml
- jobs.ethiojobs.net/rss (for Ethiopian opportunities)
- Chevening: chevening.org (use Google CSE)
- Fulbright: us.fulbrightonline.org (use Google CSE)
- DAAD: daad.de (use Google CSE)
- Commonwealth: cscuk.fcdo.gov.uk (use Google CSE)
- World Bank YPP: worldbank.org/ypp (use Google CSE)
- UN Jobs: jobs.un.org (use Google CSE)

---

Start implementation in this order:
1. Project setup + Firebase
2. Auth (login, signup, Google sign-in)
3. Onboarding screens
4. Profile setup (3 steps + CV upload)
5. Opportunity model + Firestore
6. Home page + opportunity cards
7. Cloud Functions (scraper + matcher)
8. Gemini AI integration
9. Search + filter
10. Saved + tracker
11. Notifications
12. Gamification (streaks)
13. Play Store assets + release build
`;

const APP_OVERVIEW = `ScholarPath is an AI-powered Flutter app for Ethiopian students seeking international scholarships, fellowships, internships, and academic opportunities worldwide.

KEY FEATURES:
• AI Profile Matching — Gemini AI matches opportunities to the user's CV and academic profile with a % match score
• Smart CV Parser — Upload PDF/DOCX CV and AI extracts structured data automatically
• Real-time Opportunity Feed — Scraped from 10+ free RSS feeds and scholarship websites every 6 hours
• Deadline Tracker — Opportunities auto-expire when deadline passes; urgent ones highlighted in red
• Application Kanban — Track applications from Researching → Applied → Interview → Accepted
• Duolingo-Style Notifications — Daily reminders, streak tracking, "don't miss your deadline" alerts
• Ethiopian + International — Includes local Ethiopian opportunities, focus on international scholarships

TECH STACK:
• Flutter 3.19+ (Android + iOS)
• Firebase (Auth, Firestore, Storage, FCM, Cloud Functions)
• Riverpod (state management)
• GoRouter (navigation)
• Google Gemini API (free tier — AI matching + CV parsing)
• Google Custom Search API (free — 100 queries/day)
• RSS Feed scraping (completely free)

OPPORTUNITY TYPES COVERED:
Masters Scholarships | PhD Funding | Fellowships | Postdoc | Internships | Summer Programs | Research Grants | Conference Grants | Ethiopian Opportunities

TOP SOURCES SCRAPED:
Fulbright | Chevening | DAAD | Commonwealth | World Bank YPP | OpportunityDesk | Scholars4Dev | AfterSchoolAfrica | UN Jobs | EthioJobs`;

export default function ScholarPathGuide() {
  const [activeTab, setActiveTab] = useState(0);
  const [copied, setCopied] = useState(null);
  const [expandedPrompt, setExpandedPrompt] = useState(null);

  const copy = (text, id) => {
    navigator.clipboard.writeText(text).catch(() => {});
    setCopied(id);
    setTimeout(() => setCopied(null), 2000);
  };

  return (
    <div style={{ fontFamily: "var(--font-sans)", color: "var(--color-text-primary)", maxWidth: "100%" }}>
      <h2 className="sr-only">ScholarPath Flutter App — Complete Development Guide</h2>

      {/* Header */}
      <div style={{
        background: "linear-gradient(135deg, #1A237E 0%, #283593 50%, #1A237E 100%)",
        borderRadius: "var(--border-radius-lg)",
        padding: "1.5rem",
        marginBottom: "1rem",
        position: "relative",
        overflow: "hidden",
      }}>
        <div style={{
          position: "absolute", top: -20, right: -20,
          width: 120, height: 120, borderRadius: "50%",
          background: "rgba(255,179,0,0.15)",
        }} />
        <div style={{ display: "flex", alignItems: "center", gap: "0.75rem", marginBottom: "0.5rem" }}>
          <span style={{ fontSize: 28 }}>🎓</span>
          <div>
            <div style={{ color: "#FFB300", fontWeight: 600, fontSize: 20 }}>ScholarPath</div>
            <div style={{ color: "rgba(255,255,255,0.75)", fontSize: 13 }}>AI Scholarship & Opportunity Finder for Ethiopia</div>
          </div>
        </div>
        <div style={{ display: "flex", gap: "0.5rem", flexWrap: "wrap", marginTop: "0.75rem" }}>
          {["Flutter", "Firebase", "Riverpod", "Gemini AI", "Play Store"].map(tag => (
            <span key={tag} style={{
              background: "rgba(255,255,255,0.12)", color: "#E3F2FD",
              fontSize: 11, fontWeight: 500, padding: "3px 10px",
              borderRadius: 20, border: "1px solid rgba(255,255,255,0.2)",
            }}>{tag}</span>
          ))}
        </div>
      </div>

      {/* Tabs */}
      <div style={{
        display: "flex", gap: 4, marginBottom: "1rem",
        background: "var(--color-background-secondary)",
        borderRadius: "var(--border-radius-md)",
        padding: 4,
      }}>
        {TABS.map((tab, i) => (
          <button key={i} onClick={() => setActiveTab(i)} style={{
            flex: 1, padding: "8px 4px", fontSize: 12, fontWeight: 500,
            border: "none", cursor: "pointer", borderRadius: 6,
            transition: "all 0.2s",
            background: activeTab === i ? "var(--color-background-primary)" : "transparent",
            color: activeTab === i ? "#1A237E" : "var(--color-text-secondary)",
            boxShadow: activeTab === i ? "0 1px 4px rgba(0,0,0,0.1)" : "none",
          }}>{tab}</button>
        ))}
      </div>

      {/* Tab 1: Overview */}
      {activeTab === 0 && (
        <div>
          <div style={{
            background: "var(--color-background-primary)",
            border: "0.5px solid var(--color-border-tertiary)",
            borderRadius: "var(--border-radius-lg)", padding: "1.25rem",
            marginBottom: "1rem",
          }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "1rem" }}>
              <span style={{ fontWeight: 600, fontSize: 15 }}>📋 App Overview</span>
              <button onClick={() => copy(APP_OVERVIEW, 'overview')} style={{
                fontSize: 12, padding: "4px 12px", borderRadius: 6,
                border: "0.5px solid var(--color-border-secondary)",
                background: "transparent", cursor: "pointer",
                color: "var(--color-text-secondary)",
              }}>{copied === 'overview' ? "✓ Copied!" : "Copy"}</button>
            </div>
            <pre style={{
              fontSize: 12.5, lineHeight: 1.8, margin: 0,
              color: "var(--color-text-secondary)", whiteSpace: "pre-wrap",
              fontFamily: "var(--font-sans)",
            }}>{APP_OVERVIEW}</pre>
          </div>

          {/* Architecture Flow */}
          <div style={{ fontWeight: 600, fontSize: 14, marginBottom: "0.75rem" }}>🏗️ Architecture Overview</div>
          {[
            { icon: "📱", layer: "Flutter App", desc: "Riverpod + GoRouter + Clean Architecture", color: "#1A237E" },
            { icon: "🔥", layer: "Firebase Backend", desc: "Auth + Firestore + Storage + FCM + Functions", color: "#FF6F00" },
            { icon: "🤖", layer: "Gemini AI", desc: "CV Parsing + Profile-Opportunity Matching", color: "#0097A7" },
            { icon: "🌐", layer: "Data Sources", desc: "RSS Feeds + Google Custom Search + Scrapers", color: "#388E3C" },
            { icon: "📲", layer: "Notifications", desc: "FCM Push + Local Notifications + Streaks", color: "#7B1FA2" },
          ].map((item, i) => (
            <div key={i} style={{
              display: "flex", alignItems: "center", gap: "1rem",
              background: "var(--color-background-primary)",
              border: "0.5px solid var(--color-border-tertiary)",
              borderRadius: "var(--border-radius-md)",
              padding: "0.75rem 1rem", marginBottom: 8,
              borderLeft: `4px solid ${item.color}`,
            }}>
              <span style={{ fontSize: 20 }}>{item.icon}</span>
              <div>
                <div style={{ fontWeight: 600, fontSize: 13, color: item.color }}>{item.layer}</div>
                <div style={{ fontSize: 12, color: "var(--color-text-secondary)", marginTop: 2 }}>{item.desc}</div>
              </div>
            </div>
          ))}

          <div style={{ fontWeight: 600, fontSize: 14, margin: "1rem 0 0.75rem" }}>📅 Recommended Build Order</div>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 8 }}>
            {[
              "1. Firebase + Auth", "2. Onboarding",
              "3. Profile Setup", "4. CV Upload + Gemini",
              "5. Opportunity Model + Firestore", "6. Home Dashboard",
              "7. Cloud Functions (scraper)", "8. Search + Filter",
              "9. Saved + Tracker", "10. Notifications + Streaks",
              "11. Play Store Assets", "12. Deploy 🚀"
            ].map((step, i) => (
              <div key={i} style={{
                background: i < 6 ? "#E8EAF6" : "#F3E5F5",
                borderRadius: "var(--border-radius-md)",
                padding: "8px 12px", fontSize: 12, fontWeight: 500,
                color: i < 6 ? "#1A237E" : "#7B1FA2",
              }}>{step}</div>
            ))}
          </div>
        </div>
      )}

      {/* Tab 2: Grok Prompts */}
      {activeTab === 1 && (
        <div>
          <div style={{
            background: "#FFF8E1", border: "1px solid #FFB300",
            borderRadius: "var(--border-radius-md)", padding: "0.75rem 1rem",
            fontSize: 12.5, color: "#7B5800", marginBottom: "1rem",
          }}>
            💡 Copy each prompt below and paste it into <strong>Grok Imagine AI</strong>, <strong>Midjourney</strong>, or <strong>Leonardo.ai</strong> to generate UI reference screens. Then use those images as design references in Cursor.
          </div>
          <div style={{ marginBottom: "0.5rem", fontSize: 13, color: "var(--color-text-secondary)" }}>
            {GROK_PROMPTS.length} screens — click any to expand
          </div>
          {GROK_PROMPTS.map((item, i) => (
            <div key={i} style={{
              background: "var(--color-background-primary)",
              border: expandedPrompt === i
                ? "1px solid #1A237E"
                : "0.5px solid var(--color-border-tertiary)",
              borderRadius: "var(--border-radius-md)",
              marginBottom: 8, overflow: "hidden",
            }}>
              <button
                onClick={() => setExpandedPrompt(expandedPrompt === i ? null : i)}
                style={{
                  width: "100%", textAlign: "left", padding: "0.875rem 1rem",
                  background: "transparent", border: "none", cursor: "pointer",
                  display: "flex", justifyContent: "space-between", alignItems: "center",
                }}
              >
                <span style={{ fontWeight: 600, fontSize: 13, color: expandedPrompt === i ? "#1A237E" : "var(--color-text-primary)" }}>
                  {item.screen}
                </span>
                <span style={{ fontSize: 16, color: "var(--color-text-secondary)" }}>
                  {expandedPrompt === i ? "−" : "+"}
                </span>
              </button>
              {expandedPrompt === i && (
                <div style={{ padding: "0 1rem 1rem" }}>
                  <div style={{
                    background: "var(--color-background-secondary)",
                    borderRadius: "var(--border-radius-md)",
                    padding: "0.875rem",
                    fontSize: 13, lineHeight: 1.7,
                    color: "var(--color-text-primary)",
                    marginBottom: "0.75rem",
                    whiteSpace: "pre-wrap",
                  }}>{item.prompt}</div>
                  <button
                    onClick={() => copy(item.prompt, `grok-${i}`)}
                    style={{
                      padding: "8px 16px", borderRadius: 8,
                      background: copied === `grok-${i}` ? "#1A237E" : "transparent",
                      color: copied === `grok-${i}` ? "white" : "#1A237E",
                      border: "1.5px solid #1A237E",
                      cursor: "pointer", fontSize: 13, fontWeight: 500,
                      transition: "all 0.2s",
                    }}
                  >
                    {copied === `grok-${i}` ? "✓ Copied!" : "📋 Copy Prompt"}
                  </button>
                </div>
              )}
            </div>
          ))}
        </div>
      )}

      {/* Tab 3: Cursor Prompt */}
      {activeTab === 2 && (
        <div>
          <div style={{
            background: "#E8EAF6", border: "1px solid #3949AB",
            borderRadius: "var(--border-radius-md)", padding: "0.75rem 1rem",
            fontSize: 12.5, color: "#1A237E", marginBottom: "1rem",
          }}>
            ⚡ This is the complete technical specification for Cursor AI. Copy the entire prompt and paste it as your first message in a new Cursor project. It includes everything: folder structure, all code patterns, Firebase setup, APIs, and Play Store deployment.
          </div>
          <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "0.75rem" }}>
            <span style={{ fontWeight: 600, fontSize: 14 }}>Complete Cursor Development Prompt</span>
            <button
              onClick={() => copy(CURSOR_PROMPT, 'cursor')}
              style={{
                padding: "10px 20px", borderRadius: 8,
                background: copied === 'cursor' ? "#1B5E20" : "#1A237E",
                color: "white", border: "none",
                cursor: "pointer", fontSize: 13, fontWeight: 600,
                transition: "all 0.2s",
              }}
            >
              {copied === 'cursor' ? "✓ Copied to Clipboard!" : "📋 Copy Full Cursor Prompt"}
            </button>
          </div>
          <div style={{
            background: "var(--color-background-primary)",
            border: "0.5px solid var(--color-border-tertiary)",
            borderRadius: "var(--border-radius-lg)",
            padding: "1rem",
            maxHeight: 520, overflowY: "auto",
          }}>
            <pre style={{
              fontSize: 12, lineHeight: 1.7, margin: 0,
              color: "var(--color-text-secondary)", whiteSpace: "pre-wrap",
              fontFamily: "var(--font-mono)",
            }}>{CURSOR_PROMPT}</pre>
          </div>
          <div style={{ marginTop: "1rem", fontWeight: 600, fontSize: 14, marginBottom: "0.75rem" }}>
            🗂️ What's Included in the Cursor Prompt
          </div>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 8 }}>
            {[
              "✅ Complete pubspec.yaml", "✅ Full folder structure",
              "✅ Color system (AppColors)", "✅ Typography (AppTextStyles)",
              "✅ Theme (Material Design 3)", "✅ GoRouter navigation",
              "✅ Opportunity data model", "✅ Home page spec",
              "✅ Cloud Functions (scraper)", "✅ Gemini AI integration",
              "✅ Notification system", "✅ Riverpod patterns",
              "✅ Profile setup 3-step", "✅ CV upload + parser",
              "✅ Kanban tracker", "✅ Play Store checklist",
              "✅ Free API sources", "✅ RSS feeds list",
            ].map((item, i) => (
              <div key={i} style={{
                fontSize: 12, padding: "6px 10px",
                background: "var(--color-background-secondary)",
                borderRadius: "var(--border-radius-md)",
                color: "var(--color-text-secondary)",
              }}>{item}</div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}

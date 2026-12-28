<div align="center">

<img src="assets/icon/formly_icon_512.png" alt="Formly App Icon" width="112" height="112" />

# formly

**forms made simple**

*An offline-first Flutter application for guided multi-step form wizards, form preparation guides, document checklists, eligibility checks, and interactive quizzes — built with Material 3 and Clean Architecture.*

[![Flutter](https://img.shields.io/badge/Flutter-3.47.9-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13.7-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Material 3](https://img.shields.io/badge/Design-Material%203-0F2547)](https://m3.material.io)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Web-15803D)](#18-apk-build-and-installation-instructions)
[![Version](https://img.shields.io/badge/Version-1.0.0%2B1-1E3A6D)](pubspec.yaml)

</div>

---

## Table of Contents

1. [Project Title](#1-project-title)
2. [App Name and APK File Name](#2-app-name-and-apk-file-name)
3. [Tagline](#3-tagline)
4. [Project Overview](#4-project-overview)
5. [Problem Statement](#5-problem-statement)
6. [Proposed Solution](#6-proposed-solution)
7. [Objectives](#7-objectives)
8. [Key Features](#8-key-features)
9. [Target End Users](#9-target-end-users)
10. [User Roles and Use Cases](#10-user-roles-and-use-cases)
11. [Useful UI Layouts](#11-useful-ui-layouts)
12. [Technical Architecture](#12-technical-architecture)
13. [Technical Flow](#13-technical-flow)
14. [Technologies Used](#14-technologies-used)
15. [Project Folder Structure](#15-project-folder-structure)
16. [Installation and Setup Instructions](#16-installation-and-setup-instructions)
17. [How to Run the Application](#17-how-to-run-the-application)
18. [APK Build and Installation Instructions](#18-apk-build-and-installation-instructions)
19. [Testing and Validation](#19-testing-and-validation)
20. [Future Enhancements](#20-future-enhancements)
21. [Project Benefits](#21-project-benefits)
22. [Conclusion](#22-conclusion)

---

## 1. Project Title

**formly**

---

## 2. App Name and APK File Name

| Attribute | Value |
| :--- | :--- |
| **App Name** | `Formly` |
| **Android Package / Application ID** | `com.formly.app` |
| **Version** | `1.0.0+1` (`versionName: 1.0.0`, `versionCode: 1`) |
| **Release APK File Name** | `app-release.apk` |
| **Release APK Output Path** | `build/app/outputs/flutter-apk/app-release.apk` |
| **Latest Built APK Size** | `55.6 MB` (`58,324,636 bytes`) |
| **Launcher Icon Asset** | `assets/icon/formly_icon_512.png` (and Android adaptive icons) |
| **Supported Platforms** | Android & Web |

> **Signing note:** In [`android/app/build.gradle.kts`](android/app/build.gradle.kts), the `release` build type currently uses `signingConfigs.getByName("debug")` so local release builds work out of the box. Configure a production keystore before publishing to Google Play.

---

## 3. Tagline

> **"forms made simple"**

*(Defined in [`lib/core/constants/app_constants.dart`](lib/core/constants/app_constants.dart) as `AppConstants.appTagline`.)*

---

## 4. Project Overview

**Formly** is a cross-platform Flutter application (targeting **Android** and **Web**) designed to make discovering, preparing for, validating, and completing structured forms straightforward and stress-free. Built on **Clean Architecture** and **Material 3**, Formly combines:

- **Interactive multi-step form wizards** with 11 dynamic field types, live per-step validation, clickable step progress, and a dedicated **Review & Submit** step.
- **A practical form preparation toolkit** covering a searchable 12-item form directory, 6 service categories, 3 step-by-step interactive guides, interactive document checklists, 4 sample application forms with common mistakes, a deterministic eligibility checker, and 3 MCQ readiness quizzes.
- **Offline-first local persistence** using `SharedPreferences` across authentication, submissions, bookmarks, checklists, guide progress, quiz scores, notifications, help tickets, theme mode, onboarding completion, search history, and selected language (**English**, **Tamil**, **Hindi**).
- **Optional Firebase Cloud integration** (`firebase_auth` and `cloud_firestore`) with automatic offline fallback so the app runs cleanly right after cloning—even before `flutterfire configure` is executed.

---

## 5. Problem Statement

People regularly need to complete official, academic, employment, and feedback forms, yet the process commonly breaks down because:

1. **Unclear requirements upfront** — applicants often discover missing documents, income proofs, or formatting rules only halfway through filling a form.
2. **Long, intimidating single-page forms** — walls of inputs without progress tracking lead to typos, skipped required fields, and abandoned drafts.
3. **Lack of practical preparation tools** — users have to jump between scattered websites to check basic eligibility, read sample filled forms, or track checklists.
4. **No offline continuity or submission record** — on unreliable connections, form progress and past submission summaries can be lost easily.
5. **Language and accessibility barriers** — users who prefer regional languages, larger font scales, dark mode, or generous touch targets are often poorly served.

---

## 6. Proposed Solution

Formly solves these problems inside a single, offline-first mobile and web companion:

- **Guided Multi-Step Wizards:** Breaks forms into digestible steps with inline validation, unsaved-draft discard confirmation, and a review step with quick-edit links back to any step.
- **Prepare Once, Submit Smoothly:** Pairs wizards with a categorized directory (`Identity`, `Education`, `Income`, `Residence`, `Employment`, `Government Schemes`), interactive guides, document checklists, sample filled forms with common-mistake callouts, and a rule-based eligibility checker.
- **Interactive Readiness Checks:** Helps users verify knowledge through MCQ quizzes with explanations and persisted best scores.
- **Offline-First + Cloud-Ready Storage:** Persists all user data locally in `SharedPreferences` immediately, while providing `FirebaseBootstrap`, `AuthController`, and `SyncController` to seamlessly switch to **Firebase Authentication** and **Cloud Firestore** when configured.
- **Inclusive UX:** Delivers **English (`en`)**, **Tamil (`ta`)**, and **Hindi (`hi`)** localization, **System / Light / Dark** Material 3 themes, clamped accessible font scaling (`0.85x–2.0x`), 48dp+ touch targets, responsive phone/wide layouts, and smooth motion transitions.

---

## 7. Objectives

| # | Objective | How Formly Delivers It |
| :-: | :--- | :--- |
| 1 | **Simplify complex forms** | Divides each template into guided steps with live validation and a final review screen. |
| 2 | **Prevent common mistakes** | Includes sample forms, common-mistake notes, interactive document checklists, and preparation guides. |
| 3 | **Provide instant readiness insight** | Offers a deterministic eligibility checker (`EvaluateEligibility`) and 3 MCQ quizzes with score tracking. |
| 4 | **Work reliably offline** | Persists submissions, bookmarks, checklists, progress, quizzes, settings, and sessions via `SharedPreferences`. |
| 5 | **Support optional cloud sync** | Wires `firebase_auth` and `cloud_firestore` with user-isolated security rules (`firestore.rules`). |
| 6 | **Ensure accessibility & inclusivity** | Supports English, Tamil, and Hindi, light/dark themes, responsive breakpoints, and font-scale clamping. |
| 7 | **Maintain clean, testable code** | Separates `core/`, `domain/`, `data/`, `di/`, and `presentation/` layers with 19 automated test files. |

---

## 8. Key Features

Every feature listed below is implemented directly in the repository:

### 8.1 Multi-Step Dynamic Form Wizards
Three ready-to-use multi-step wizard templates seeded in [`form_template_seed.dart`](lib/data/datasources/form_template_seed.dart):

| Wizard Template | Steps | Purpose |
| :--- | :--- | :--- |
| **Profile Setup** | Personal Info → Role & Experience → Preferences | Build a complete member profile with role and preferences |
| **Product Feedback** | Overall Experience → Suggestions → Follow-up | Rate product experience and share actionable improvements |
| **Community Survey** | About You → Usage Habits → Closing Thoughts | Quick multi-step pulse survey on habits and goals |

Supported dynamic field types (**11 total**, defined in `FormFieldType`):
`text`, `email`, `phone`, `multiline`, `dropdown`, `radio`, `checkboxGroup`, `toggle`, `rating`, `slider`, and `date`.

Additional wizard capabilities:
- Per-step inline validation via [`FormValidators`](lib/core/utils/form_validators.dart) (required, min/max length, email regex, phone regex, minimum checkbox selections, rating, date).
- Clickable step progress header (`StepProgressHeader`) to revisit completed steps.
- Dedicated **Review & Submit** step (`WizardReviewStep`) with edit jump-backs.
- Unsaved-draft discard confirmation dialog when navigating back.
- Submission success animation and automatic redirect to **History** with a snackbar action to view full details.

### 8.2 Offline-First Submission History
- Locally persisted submission history (`SharedPreferences` under `formly_submissions_v1`).
- Search and category filtering across saved submissions.
- Step-by-step **Submission Detail** view (`SubmissionDetailPage`).
- Delete individual submissions or clear all submissions.

### 8.3 Form Directory & Smart Search
- **6 Service Categories** (`service_category_seed.dart`): *Identity*, *Education*, *Income*, *Residence*, *Employment*, and *Government Schemes*.
- **12 Directory Forms** (`directory_form_seed.dart`): *Aadhaar Address Update*, *PAN Card Application*, *Scholarship Application*, *Bonafide Certificate Request*, *Income Certificate Form*, *Tax Declaration Summary*, *Domicile Certificate*, *Rental Agreement Checklist*, *Job Application Profile*, *Experience Verification*, *Health Insurance Enrollment*, and *Citizen Scheme Feedback*.
- **Form Detail Page** (`FormDetailPage`) with structured overview and launch options.
- **Smart Search Panel** (`SmartSearchPanel`) backed by `SearchHistoryController` to remember recent searches (`formly_recent_searches_v1`).

### 8.4 Form Preparation Toolkit
- **Interactive Step-by-Step Guides** (`3` seeded guides in `form_guide_seed.dart`: *Preparing Your Profile Details*, *Writing Helpful Product Feedback*, *Quick Checklist for Community Surveys*) with saved per-step progress (`GuideProgressController`).
- **Interactive Document Checklists** (`DocumentChecklistPage` / `DocumentChecklistController`) with persistent checkmarks across sessions.
- **Sample Application Forms** (`4` seeded examples in `sample_form_seed.dart`: *Aadhaar Address Update*, *PAN Card (Form 49A)*, *Scholarship Application*, *Income Certificate*) showing filled examples and common mistakes.
- **Eligibility Checker** (`EligibilityCheckerPage` / `EvaluateEligibility`) — pure deterministic evaluator scoring 6 key forms (*PAN Card Application*, *Aadhaar Address Update*, *Scholarship Application*, *Income Certificate Form*, *Domicile Certificate*, *Health Insurance Enrollment*) as **Eligible**, **Likely**, or **Not Matched** based on age, income bracket, residence type, local residency, and student status.
- **Interactive MCQ Quizzes** (`3` seeded quizzes in `quiz_seed.dart`: *Identity & KYC Basics*, *Scholarships & Certificates*, *Application Readiness Check*) with answer explanations and persisted best scores (`QuizScoreController`).

### 8.5 Bookmarks, Saved Guides & Collections
- Bookmark guides and organize them into custom collections (`SavedGuidesPage` / `SavedGuidesController`).
- Search within saved guides and jump directly into related form wizards or checklists.
- Badge count surfaced directly in the mobile app bar.

### 8.6 Notifications & Reminders
- In-app **Notifications** page (`NotificationsPage` / `NotificationsController`) aggregating reminders for incomplete checklists, saved guides, and **3** seeded verified announcements (*Scholarship Checklist Window Open*, *Updated PAN Form 49A Guidance*, *Reminder: Use Recent Address Proofs*).
- Live unread badge indicator on the notifications bell icon.

### 8.7 Authentication, Guest Access & Optional Firebase Cloud Sync
- Full auth flow under `lib/presentation/pages/auth/`: **Login**, **Sign Up** (with password strength indicator `0–4`), **Forgot Password**, and **Guest Access**.
- **Automatic Offline-First Fallback:** Runs cleanly with local `SharedPreferences` sessions (`formly_auth_session_v1`, `formly_auth_users_v1`) before Firebase is configured.
- **Live Firebase Support:** When configured via `flutterfire configure` (see [`FIREBASE_SETUP.md`](FIREBASE_SETUP.md)), switches to **Firebase Authentication** (Email/Password & Anonymous) and **Cloud Firestore** sync for:
  - `users/{uid}` — user profile (`fullName`, `email`, `isGuest`, `updatedAt`)
  - `users/{uid}/sync/progress` — saved guide bookmarks, custom collections, document checklists, guide progress, and quiz scores
- Per-user isolation enforced by [`firestore.rules`](firestore.rules) (default-deny for all other paths).

### 8.8 Help Centre & Settings
- **Help Centre** (`HelpCenterPage` / `HelpCenterController`) with:
  - **10** searchable, category-filterable FAQs (`faq_seed.dart`).
  - Copyable support email (`support@formly.app`).
  - Contact Support ticket dialog, Feedback dialog with star rating, and Report Incorrect Information dialog (stored locally under `formly_help_tickets_v1`).
- **Profile & Settings** (`ProfilePage`, `SettingsPage`): account summary, saved guides/quiz stats, theme mode switcher (`System`, `Light`, `Dark`), language selector, replay onboarding, cloud sync trigger, and sign out.

### 8.9 Multilingual Support (i18n)
- **3 Languages** implemented in [`language_controller.dart`](lib/core/localization/language_controller.dart) and [`app_strings.dart`](lib/core/localization/app_strings.dart):
  - **English** (`en`)
  - **Tamil / தமிழ்** (`ta`)
  - **Hindi / हिन्दी** (`hi`)
- Persistent language selection via bottom-sheet picker (`showLanguageSelectorSheet`).

### 8.10 UI Polish, Animations & Accessibility
- Custom transitions and effects under `lib/core/animations/`: `app_page_transitions.dart`, `interactive_animations.dart`, `loading_effects.dart` (shimmer), and `success_animations.dart`.
- **Poppins** typography via `google_fonts` with Material 3 Navy Blue, White, and Light Grey color tokens (`AppColors`).
- Clamped `TextScaler` (`0.85x–2.0x`) in `FormlyApp` and responsive layout helpers (`ResponsiveLayout`).
- Onboarding walkthrough (`OnboardingPage`) featuring 3 illustrated slides (*Form Discovery*, *Document Requirements*, *Step-by-Step Guidance*).

---

## 9. Target End Users

| User Group | Primary Needs Addressed by Formly |
| :--- | :--- |
| **Students** | Scholarship applications, bonafide certificates, income certificates, sample forms, and MCQ readiness quizzes. |
| **First-Time Applicants & Citizens** | Aadhaar updates, PAN card (Form 49A), domicile/residence certificates, eligibility previews, and document checklists. |
| **Job Seekers & Professionals** | Job application profiles, experience verification, tax declaration summaries, and organized submission history. |
| **Regional-Language Users** | Accessible interface in English, Tamil (`தமிழ்`), and Hindi (`हिन्दी`) with larger font scaling support. |
| **Users on Intermittent Connections** | Offline-first architecture that works reliably without constant internet access. |
| **Teams / Demo Evaluators** | Clean multi-step Profile Setup, Product Feedback, and Community Survey wizards with structured review and history. |

---

## 10. User Roles and Use Cases

Formly operates strictly on the client-side/authenticated-user model (there is no separate admin dashboard in this app):

| Role | How Accessed | Key Use Cases |
| :--- | :--- | :--- |
| **First-Time Visitor** | App launch (`SplashPage` → `OnboardingPage`) | Understand discovery, document requirements, and step-by-step guidance via 3 onboarding slides (can also be replayed from Settings). |
| **Guest User** | **Guest Access** screen (local session or Firebase Anonymous Auth) | Explore the directory, run eligibility checks, use checklists/guides/quizzes, bookmark forms, and submit multi-step wizards offline without creating a password account. |
| **Registered User** | **Sign Up / Login** (local fallback or Firebase Email/Password) | Full access to all features with persistent profile identity, password reset support (when Firebase is enabled), and account-scoped Cloud Firestore sync (`users/{uid}`). |

---

## 11. Useful UI Layouts

### 11.1 Responsive Navigation Shell (`AppShellPage`)

| Screen Width | Navigation Pattern | Chrome |
| :--- | :--- | :--- |
| **Compact / Mobile** (`< 840 px`) | Bottom `NavigationBar` with 4 destinations (`Home`, `Directory`, `History`, `Profile`) + history badge | Top `AppBar` with Language, Notifications (unread badge), Saved Guides (count badge), and Light/Dark theme toggle |
| **Wide / Tablet & Web** (`>= 840 px`) | Side `NavigationRail` with `FormlyLogo`, 4 destinations, and bottom theme toggle | No top `AppBar`; content expands inside `SafeArea` with max widths (`960 px` content, `720 px` wizard) |

### 11.2 Design System & Theme Tokens (`AppColors` & `AppTheme`)

| Token Role | Light Mode | Dark Mode |
| :--- | :--- | :--- |
| **Primary** | `#0F2547` (Navy Primary) | `#8AB4F8` (Navy Bright) |
| **Background / Surface** | `#F3F5F8` (Light Background) | `#0A1220` (Midnight Navy) |
| **Card / Lowest Surface** | `#FFFFFF` (White) | `#121D31` (Dark Card) |
| **Muted Surface** | `#EEF1F6` | `#1A2842` |
| **Border / Outline Variant** | `#E1E6EE` | `#253552` |
| **Primary Text** | `#101828` | `#F2F5FA` |
| **Secondary Text** | `#5B6779` | `#A0AEC0` |
| **Semantic Feedback** | Success `#15803D` · Warning `#B45309` · Error `#DC2626` | Material 3 tuned dark accents |
| **Typography** | **Poppins** (`google_fonts`) | **Poppins** (`google_fonts`) |

### 11.3 Primary Screen Inventory

| Area | Pages |
| :--- | :--- |
| **Entry & Auth** | `SplashPage`, `OnboardingPage`, `LoginPage`, `SignupPage`, `ForgotPasswordPage`, `GuestAccessPage` |
| **Core Tabs** | `ExploreFormsPage` (Home), `FormDirectoryPage` (Directory), `HistoryPage` (History), `ProfilePage` (Profile) |
| **Wizard & Records** | `FormWizardPage`, `SubmissionDetailPage`, `FormDetailPage` |
| **Preparation Tools** | `InteractiveGuidePage`, `DocumentChecklistPage`, `EligibilityCheckerPage`, `SampleFormsPage`, `QuizzesPage` |
| **Utilities** | `SavedGuidesPage`, `NotificationsPage`, `HelpCenterPage`, `SettingsPage` |

---

## 12. Technical Architecture

Formly follows **Clean Architecture** wired together through a lightweight manual dependency injection container ([`ServiceLocator`](lib/di/service_locator.dart)) and Flutter's built-in `ChangeNotifier` + `ListenableBuilder` reactive pattern.

```mermaid
flowchart TB
    subgraph Presentation["Presentation Layer (lib/presentation/)"]
        Pages["Pages (22 screens)"]
        Widgets["Reusable Widgets (15 components)"]
        Controllers["ChangeNotifier Controllers (13)"]
    end

    subgraph Domain["Domain Layer (lib/domain/)"]
        Entities["Entities (13)"]
        UseCases["Use Cases (6)"]
        RepoContracts["Repository Interfaces (3)"]
    end

    subgraph Data["Data Layer (lib/data/)"]
        RepoImpl["Repository Implementations (2)"]
        Models["Data Models (4)"]
        LocalDS["SharedPrefsSubmissionLocalDataSource"]
        CloudDS["FirestoreSyncService"]
        Seeds["Static Seed Datasources (8)"]
    end

    subgraph Core["Core & DI (lib/core/ & lib/di/)"]
        Locator["ServiceLocator"]
        Bootstrap["FirebaseBootstrap"]
        ThemeI18n["Theme · i18n · Animations · Validators"]
    end

    Pages --> Widgets
    Pages --> Controllers
    Controllers --> UseCases
    Controllers --> RepoContracts
    Controllers --> Seeds
    UseCases --> RepoContracts
    RepoImpl -. implements .-> RepoContracts
    CloudDS -. implements .-> RepoContracts
    RepoImpl --> LocalDS
    RepoImpl --> Models
    Models --> Entities
    Locator --> Controllers
    Locator --> UseCases
    Locator --> RepoImpl
    Locator --> CloudDS
    Bootstrap --> CloudDS
    Core --> Presentation
```

### Architecture Highlights
- **Dependency Inversion:** Domain defines `FormTemplateRepository`, `SubmissionRepository`, and `CloudSyncRepository`; Data implements them cleanly.
- **Deterministic Business Logic:** Form validation (`FormValidators`) and eligibility evaluation (`EvaluateEligibility`) are pure Dart classes with zero Flutter UI dependencies, making unit testing fast and reliable.
- **Graceful Cloud Fallback:** `FirebaseBootstrap.isInitialized` gates live calls in both `AuthController` and `FirestoreSyncService` so the app operates seamlessly in offline mode.

---

## 13. Technical Flow

### 13.1 App Launch & Routing Flow

```mermaid
flowchart TD
    Start(["main()"]) --> Ensure["WidgetsFlutterBinding.ensureInitialized()"]
    Ensure --> FB["FirebaseBootstrap.initialize()"]
    FB -->|"No firebase_options.dart"| Offline["Offline-first mode"]
    FB -->|"Configured"| Live["Firebase Auth + Firestore mode"]
    Offline --> DI["ServiceLocator.create()"]
    Live --> DI
    DI --> Load["Load SharedPreferences & controllers"]
    Load --> Splash["FormlyApp → SplashPage"]
    Splash --> CheckOnboard{"Onboarding completed?"}
    CheckOnboard -- "No" --> Onboard["OnboardingPage (3 slides)"]
    Onboard --> CheckAuth{"Authenticated?"}
    CheckOnboard -- "Yes" --> CheckAuth
    CheckAuth -- "No" --> Login["LoginPage (Sign Up / Forgot / Guest)"]
    Login --> Shell["AppShellPage"]
    CheckAuth -- "Yes" --> Shell
```

### 13.2 Form Wizard Input-to-Storage Flow

```mermaid
sequenceDiagram
    actor User
    participant Shell as AppShellPage
    participant Wizard as FormWizardPage
    participant Ctrl as FormWizardController
    participant Val as FormValidators
    participant Home as HomeController
    participant UC as SaveSubmission
    participant Repo as SubmissionRepositoryImpl
    participant Prefs as SharedPreferences

    User->>Shell: Select a form template
    Shell->>Wizard: Push FormWizardPage(template)
    loop Each form step
        User->>Wizard: Enter/select field values
        Wizard->>Ctrl: Update field value
        User->>Wizard: Tap Next
        Wizard->>Ctrl: validateCurrentStep()
        Ctrl->>Val: validateField(field, value)
        alt Invalid field(s)
            Val-->>Ctrl: Error message(s)
            Ctrl-->>Wizard: Show inline field errors
        else Step valid
            Val-->>Ctrl: null
            Ctrl-->>Wizard: Advance to next step / Review
        end
    end
    User->>Wizard: Confirm details on Review step & Submit
    Wizard->>Ctrl: buildSubmission()
    Ctrl-->>Wizard: FormSubmissionEntity
    Wizard->>Home: onSubmit(submission)
    Home->>UC: call(submission)
    UC->>Repo: saveSubmission(submission)
    Repo->>Prefs: Persist JSON list (formly_submissions_v1)
    Prefs-->>Repo: OK
    Wizard-->>Shell: Pop with FormSubmissionEntity
    Shell-->>User: Switch to History tab + Snackbar("View")
```

### 13.3 Optional Cloud Sync Flow

```mermaid
flowchart LR
    User(["User taps Sync in Profile"]) --> SC["SyncController.syncNow()"]
    SC --> AuthCheck{"Signed in?"}
    AuthCheck -- "No" --> MsgSignIn["Prompt: Sign in to sync"]
    AuthCheck -- "Yes" --> CloudCheck{"Firebase initialized?"}
    CloudCheck -- "No" --> MsgLocal["Keep local & show setup hint"]
    CloudCheck -- "Yes" --> Upsert["upsertUserProfile(users/uid)"]
    Upsert --> Snap["Export bookmarks, collections, checklists, guide progress, quiz scores"]
    Snap --> Push["pushSnapshot(users/uid/sync/progress)"]
    Push --> Done["Update lastSyncedAt & statusMessage"]
```

---

## 14. Technologies Used

| Category | Technology / Package | Version / Detail | Purpose |
| :--- | :--- | :--- | :--- |
| **Framework** | Flutter | `3.47.9` (stable) | Cross-platform UI toolkit (Android & Web) |
| **Language** | Dart | `^3.13.7` | Strongly typed application language |
| **UI Design** | Material 3 | Built-in (`useMaterial3`) | Adaptive components, dynamic color tokens, `NavigationBar`/`NavigationRail` |
| **Typography** | `google_fonts` | `^9.0.0` | **Poppins** font styling across light and dark themes |
| **Icons** | `cupertino_icons` + Material Icons | `^1.0.8` | Standard icon sets (`uses-material-design: true`) |
| **Local Storage** | `shared_preferences` | `^2.5.6` | Offline-first persistence for all user data and preferences |
| **Firebase Core** | `firebase_core` | `^5.3.0` | Optional Firebase initialization (`FirebaseBootstrap`) |
| **Authentication** | `firebase_auth` | `^7.2.0` | Email/password & anonymous guest auth (with local fallback) |
| **Cloud Database** | `cloud_firestore` | `^7.3.0` | Per-user profile & progress sync (`users/{uid}`) |
| **State Management** | `ChangeNotifier` + `ListenableBuilder` | Flutter SDK | Lightweight, zero-dependency reactive state |
| **DI Pattern** | `ServiceLocator` | Custom Dart class | Manual Clean Architecture dependency wiring |
| **Linting** | `flutter_lints` | `^6.0.0` | Static analysis rules (`analysis_options.yaml`) |
| **Testing** | `flutter_test` | Flutter SDK | Unit, widget, animation, accessibility & smoke tests |
| **Android Build** | Gradle Kotlin DSL (`build.gradle.kts`) | JDK 21 · Android SDK 36 | Android compilation and APK packaging |

---

## 15. Project Folder Structure

Actual repository layout (key files and directories):

```text
FORMLY APP/
├── android/
│   ├── app/
│   │   ├── src/main/AndroidManifest.xml     # App label "Formly", adaptive launcher icons
│   │   └── build.gradle.kts                 # com.formly.app, Java/Kotlin 17, debug release signing
│   ├── build.gradle.kts
│   ├── settings.gradle.kts
│   └── gradle.properties
├── assets/
│   └── icon/
│       └── formly_icon_512.png              # Formly app icon
├── web/
│   ├── index.html
│   ├── manifest.json
│   ├── favicon.png
│   └── icons/                               # 192, 512, and maskable web icons
├── lib/
│   ├── main.dart                            # Entry point, FirebaseBootstrap & ServiceLocator init
│   ├── app.dart                             # FormlyApp Material 3 root, theme, locale, TextScaler
│   ├── di/
│   │   └── service_locator.dart             # Dependency injection container
│   ├── core/
│   │   ├── animations/
│   │   │   ├── app_page_transitions.dart
│   │   │   ├── interactive_animations.dart
│   │   │   ├── loading_effects.dart
│   │   │   └── success_animations.dart
│   │   ├── config/
│   │   │   └── firebase_bootstrap.dart
│   │   ├── constants/
│   │   │   └── app_constants.dart
│   │   ├── errors/
│   │   │   └── failures.dart
│   │   ├── localization/
│   │   │   ├── app_strings.dart
│   │   │   └── language_controller.dart
│   │   ├── theme/
│   │   │   ├── app_colors.dart
│   │   │   ├── app_spacing.dart
│   │   │   ├── app_theme.dart
│   │   │   ├── responsive_layout.dart
│   │   │   └── theme_controller.dart
│   │   ├── utils/
│   │   │   ├── date_formatter.dart
│   │   │   └── form_validators.dart
│   │   └── widgets/
│   │       ├── empty_state_view.dart
│   │       ├── language_selector_sheet.dart
│   │       ├── section_header.dart
│   │       └── status_badge.dart
│   ├── domain/
│   │   ├── entities/                        # 13 domain entities (auth, directory, eligibility, forms, guides, help, notifications, quiz, sample, service categories)
│   │   ├── repositories/
│   │   │   ├── cloud_sync_repository.dart
│   │   │   ├── form_template_repository.dart
│   │   │   └── submission_repository.dart
│   │   └── usecases/
│   │       ├── clear_submissions.dart
│   │       ├── delete_submission.dart
│   │       ├── evaluate_eligibility.dart
│   │       ├── get_form_templates.dart
│   │       ├── get_submissions.dart
│   │       └── save_submission.dart
│   ├── data/
│   │   ├── datasources/
│   │   │   ├── directory_form_seed.dart
│   │   │   ├── faq_seed.dart
│   │   │   ├── firestore_sync_service.dart
│   │   │   ├── form_guide_seed.dart
│   │   │   ├── form_template_seed.dart
│   │   │   ├── quiz_seed.dart
│   │   │   ├── sample_form_seed.dart
│   │   │   ├── service_category_seed.dart
│   │   │   ├── submission_local_datasource.dart
│   │   │   └── verified_announcements_seed.dart
│   │   ├── models/
│   │   │   ├── form_field_model.dart
│   │   │   ├── form_step_model.dart
│   │   │   ├── form_submission_model.dart
│   │   │   └── form_template_model.dart
│   │   └── repositories/
│   │       ├── form_template_repository_impl.dart
│   │       └── submission_repository_impl.dart
│   └── presentation/
│       ├── controllers/                     # 13 ChangeNotifier controllers
│       │   ├── auth_controller.dart
│       │   ├── directory_controller.dart
│       │   ├── document_checklist_controller.dart
│       │   ├── form_wizard_controller.dart
│       │   ├── guide_progress_controller.dart
│       │   ├── help_center_controller.dart
│       │   ├── home_controller.dart
│       │   ├── notifications_controller.dart
│       │   ├── onboarding_controller.dart
│       │   ├── quiz_score_controller.dart
│       │   ├── saved_guides_controller.dart
│       │   ├── search_history_controller.dart
│       │   └── sync_controller.dart
│       ├── pages/
│       │   ├── auth/
│       │   │   ├── forgot_password_page.dart
│       │   │   ├── guest_access_page.dart
│       │   │   ├── login_page.dart
│       │   │   └── signup_page.dart
│       │   ├── app_shell_page.dart
│       │   ├── document_checklist_page.dart
│       │   ├── eligibility_checker_page.dart
│       │   ├── explore_forms_page.dart
│       │   ├── form_detail_page.dart
│       │   ├── form_directory_page.dart
│       │   ├── form_wizard_page.dart
│       │   ├── help_center_page.dart
│       │   ├── history_page.dart
│       │   ├── interactive_guide_page.dart
│       │   ├── notifications_page.dart
│       │   ├── onboarding_page.dart
│       │   ├── profile_page.dart
│       │   ├── quizzes_page.dart
│       │   ├── sample_forms_page.dart
│       │   ├── saved_guides_page.dart
│       │   ├── settings_page.dart
│       │   ├── splash_page.dart
│       │   └── submission_detail_page.dart
│       └── widgets/                         # 15 reusable UI widgets
│           ├── auth_scaffold.dart
│           ├── category_style.dart
│           ├── dashboard_greeting_header.dart
│           ├── dashboard_quick_actions.dart
│           ├── directory_form_card.dart
│           ├── dynamic_field_input.dart
│           ├── form_template_card.dart
│           ├── formly_logo.dart
│           ├── guide_card.dart
│           ├── onboarding_illustration.dart
│           ├── service_category_card.dart
│           ├── smart_search_panel.dart
│           ├── step_progress_header.dart
│           ├── submission_card.dart
│           └── wizard_review_step.dart
├── test/
│   ├── widget_test.dart
│   └── unit/                                # 18 focused test files
├── analysis_options.yaml
├── FIREBASE_SETUP.md                        # Step-by-step live Firebase configuration guide
├── firestore.rules                          # Per-user Cloud Firestore security rules
├── pubspec.yaml
└── README.md
```

---

## 16. Installation and Setup Instructions

### Prerequisites
- **Flutter SDK** `3.47.9` (or compatible stable release)
- **Dart SDK** `^3.13.7` (bundled with Flutter)
- **Android Studio / Android SDK** (platform `android-36`, build-tools `36.0.0`, Java/JDK `21`) for Android builds
- **Google Chrome** or **Microsoft Edge** for web development
- **Git**

### Setup Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/devadarshan25bscit-creator/formly_apk.git
   cd formly_apk
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Verify environment**
   ```bash
   flutter doctor
   ```

4. *(Optional)* **Enable live Firebase Auth & Cloud Firestore**
   Formly runs immediately in offline-first local mode with zero extra setup. To enable live cloud authentication and Firestore sync, follow [`FIREBASE_SETUP.md`](FIREBASE_SETUP.md):
   ```powershell
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Then deploy [`firestore.rules`](firestore.rules) and pass `DefaultFirebaseOptions.currentPlatform` into `FirebaseBootstrap.initialize(...)` inside [`lib/main.dart`](lib/main.dart).

---

## 17. How to Run the Application

Run any of the following commands from the project root:

| Target | Command |
| :--- | :--- |
| **Android Device / Emulator** | `flutter run` |
| **Google Chrome (Web)** | `flutter run -d chrome` |
| **Chrome on a specific port** | `flutter run -d chrome --web-port=8080` |
| **Microsoft Edge (Web)** | `flutter run -d edge` |
| **Release mode on connected device** | `flutter run --release` |
| **Static analysis** | `flutter analyze` |
| **Run automated tests** | `flutter test` |

---

## 18. APK Build and Installation Instructions

### Build the Release APK

```powershell
flutter build apk --release
```

On Windows, if `flutter` is not on your system `PATH`, run it using the SDK path directly:

```powershell
D:\flutter\bin\flutter.bat build apk --release
```

### Build Output Details

| Property | Value |
| :--- | :--- |
| **Output File** | `build/app/outputs/flutter-apk/app-release.apk` |
| **Checksum File** | `build/app/outputs/flutter-apk/app-release.apk.sha1` |
| **Package ID** | `com.formly.app` |
| **Version** | `1.0.0+1` |
| **Size (universal APK)** | `55.6 MB` (`58,324,636 bytes`) |
| **Signing Config** | Debug key (`signingConfigs.getByName("debug")`) |

### Optional Build Variants
- **Smaller per-ABI APKs:** `flutter build apk --split-per-abi --release`
- **Google Play App Bundle (AAB):** `flutter build appbundle --release`

### Install on an Android Device

**Option A — via ADB (USB debugging enabled):**
```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

**Option B — Manual sideloading:**
1. Copy `build/app/outputs/flutter-apk/app-release.apk` to your Android device.
2. Open the APK from your device's file manager.
3. Allow *Install unknown apps* for that file manager if prompted, then tap **Install**.

> **Before Play Store release:** Replace the temporary debug signing config in [`android/app/build.gradle.kts`](android/app/build.gradle.kts) with your release upload keystore (`key.properties`).

---

## 19. Testing and Validation

Formly includes **19 automated test files** (`1` root widget test + `18` unit/feature/smoke test files):

| Test File | Coverage Focus |
| :--- | :--- |
| `test/widget_test.dart` | Root application widget rendering |
| `test/unit/all_screens_smoke_test.dart` | Full-screen smoke checks across app pages |
| `test/unit/animations_test.dart` | Transitions, interactive cards, shimmer & success animations |
| `test/unit/auth_controller_test.dart` | Sign up, login, password reset, guest session, sign out |
| `test/unit/directory_controller_test.dart` | Form directory filtering and selection |
| `test/unit/document_checklist_controller_test.dart` | Checklist toggles and persistence |
| `test/unit/evaluate_eligibility_test.dart` | Eligibility evaluation rules & sorting |
| `test/unit/firebase_sync_test.dart` | Offline fallback & Cloud Firestore sync orchestration |
| `test/unit/form_validators_test.dart` | Email, phone, text length, password strength, ratings, selections |
| `test/unit/form_wizard_controller_test.dart` | Wizard step navigation, validation, submission building |
| `test/unit/guide_progress_controller_test.dart` | Interactive guide progress tracking |
| `test/unit/help_center_controller_test.dart` | Help Centre tickets, feedback, and reports |
| `test/unit/language_controller_test.dart` | English / Tamil / Hindi switching & persistence |
| `test/unit/notifications_controller_test.dart` | Notification aggregation & unread counters |
| `test/unit/quiz_score_controller_test.dart` | Quiz scoring and persisted best scores |
| `test/unit/responsive_accessibility_test.dart` | Responsive layouts, font scaling, touch targets |
| `test/unit/saved_guides_controller_test.dart` | Bookmarks and custom collections |
| `test/unit/smart_search_test.dart` | Recent searches and directory smart search |
| `test/unit/submission_repository_test.dart` | Save, read, delete, and clear submission history |

Run all checks locally:
```bash
flutter analyze
flutter test
```

> **Verified test status:** `60/60 tests passed` across all 19 test files (`flutter test`, 2026-12-28).

---

## 20. Future Enhancements

Planned ideas that are **not yet implemented** in the current codebase:

- **Production Release Signing & Play Store Pipeline:** Configure a release upload keystore (`key.properties`) and automated CI/CD builds (GitHub Actions) for signed APKs/AABs.
- **Full Live Firebase Rollout:** Commit environment-specific `firebase_options.dart` setup via FlutterFire CLI and add Firestore sync for submitted wizard records (`users/{uid}/submissions/{submissionId}`, already permitted in `firestore.rules`).
- **Draft Auto-Save Inside Wizards:** Persist in-progress wizard drafts so users can close the app mid-form and resume later.
- **Export & Share Submissions:** Export completed submission summaries as formatted PDF or CSV files.
- **Custom Form Builder:** Allow users to create, duplicate, and edit their own custom multi-step templates.
- **Push Notifications:** Add real scheduled reminders via FCM/local notifications for upcoming deadlines.
- **Full Screen Localization:** Expand `AppStrings` coverage to translate every seeded directory form, guide, quiz, and FAQ into Tamil and Hindi.

---

## 21. Project Benefits

- **Faster, Error-Free Form Completion:** Guided steps, upfront checklists, sample forms, and live validation minimize rework and rejections.
- **Zero-Friction Usability:** Works immediately offline with no mandatory login or server dependency, plus guest access for quick exploration.
- **Strong Code Maintainability:** Clean Architecture separation makes adding new templates, field types, languages, or cloud backends straightforward.
- **Modern Cross-Platform Reach:** Single Flutter codebase powers both Android (`app-release.apk`) and Web builds.
- **Accessible & Inclusive Design:** Material 3 theming (Light/Dark), 3 languages (English, Tamil, Hindi), font-scale clamping, and responsive mobile/desktop navigation.
- **Cloud-Ready Foundation:** Firebase Authentication, Cloud Firestore sync, and least-privilege `firestore.rules` are already wired in and ready to activate.

---

## 22. Conclusion

**Formly** (*"forms made simple"*) delivers a complete, well-architected Flutter experience that goes beyond simple data entry—combining guided multi-step form wizards with practical preparation tools including a categorized directory, interactive guides, document checklists, sample forms, a deterministic eligibility checker, MCQ quizzes, notifications, a Help Centre, multilingual support, and offline-first storage ready for Firebase cloud sync.

Built with **Flutter 3.47.9**, **Dart 3.13.7**, **Material 3**, and **Clean Architecture**, the project is cleanly structured, backed by **19 automated test files**, and packaged into a ready-to-install Android release APK (`app-release.apk`).

---

<div align="center">

**Repository:** [devadarshan25bscit-creator/formly_apk](https://github.com/devadarshan25bscit-creator/formly_apk)

</div>

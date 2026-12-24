# Formly

A dynamic multi-step form wizard app built with **Flutter**, **Material 3**, and **Clean Architecture**.

## Features

- **3 Multi-Step Form Wizards**:
  - **Profile Setup** — personal info, role & experience, interests & bio
  - **Product Feedback** — star rating, satisfaction, suggestions & follow-up
  - **Community Survey** — demographics, usage habits & closing thoughts
- **11 Dynamic Field Types**: text, email, phone, multiline, dropdown, radio chips, checkbox chips, toggle switch, star rating, slider, and date picker
- **Live Per-Step Validation**: inline error messages, step progress bar, clickable completed steps, and a final **Review & Submit** step with quick edit links
- **Offline-First Submission History**: persisted locally via `SharedPreferences` with search, category filter chips, full step-by-step detail view, delete, and clear-all
- **Material 3 Light & Dark Theme**: persisted theme switcher (`System`, `Light`, `Dark`) and responsive layout (`NavigationBar` on mobile, `NavigationRail` on wide screens)

## Folder Structure

```text
lib/
├── main.dart
├── app.dart
├── di/
│   └── service_locator.dart
├── core/
│   ├── constants/
│   ├── errors/
│   ├── theme/
│   ├── utils/
│   └── widgets/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
└── presentation/
    ├── controllers/
    ├── pages/
    └── widgets/
```

## Running the App

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

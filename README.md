# Halqa Report App

A multi-platform (Android, iOS, Windows Desktop) student organization monthly reporting system built with Flutter.

## Overview

This application digitizes the monthly circle reporting process for a student organization. It supports three user roles:

| Role | Auth Method | Capabilities |
|------|-------------|-------------|
| **Admin** | Firebase Email/Password | Global management panel (future milestone) |
| **Halqa Nazim** | Firebase Email/Password | View all circles, reset access codes, view/aggregate reports, export to CSV/PDF |
| **Circle Incharge** | Circle ID + Access Code | Submit monthly reports (manpower, activities, statistics, comments) |

## Architecture

- **State Management:** Flutter Riverpod
- **Navigation:** GoRouter with auth-aware redirects
- **Backend:** Firebase (Auth + Cloud Firestore)
- **Architecture Pattern:** Feature-First with domain/data/presentation layers

```
lib/
├── core/
│   ├── router/          # GoRouter configuration with auth guards
│   ├── theme/           # AppTheme, AppColors, typography
│   └── utils/           # Constants, helpers
├── features/
│   ├── admin/           # Admin panel (placeholder)
│   ├── auth/            # Hybrid auth (Firebase + Circle code)
│   ├── circle_reporting/ # Report form, submission, models
│   └── nazim_dashboard/  # Circle management, statistics, exports
└── main.dart
```

## Key Features

### Authentication (Milestone 2)
- Firebase Auth for Admins & Nazims
- Circle ID + dynamic Access Code for Circle Incharges
- Session persistence via SharedPreferences
- Auth-aware routing with automatic redirects

### Nazim Dashboard (Milestone 3)
- Real-time circle list from Firestore
- Access code reset with confirmation dialog
- Copy-to-clipboard for access codes
- Responsive grid (desktop) / list (mobile) layout

### Circle Report Form (Milestone 4)
- 4-section form: Manpower, Activities, Statistics, Comments
- Local draft state with Riverpod
- Numeric input rows with increment/decrement controls
- Keyboard-aware padding

### Report Submission (Milestone 5)
- Deterministic document IDs (`{circleId}_{monthYear}`)
- Server timestamp metadata
- Loading/success/error state management

### Data View & Statistics (Milestone 6)
- Month filter dropdown (past 12 months)
- Real-time aggregated statistics (17 fields)
- Green gradient summary cards
- Read-only report detail view

### Export & Polish (Milestone 7)
- **CSV Export:** 28-column Excel-compatible file (saves to Downloads on desktop, shares on mobile)
- **PDF Export:** Professional A4 summary with tables, green-branded header, per-circle breakdowns
- Desktop hover effects (scale, shadow, highlight)
- Responsive grid breakpoints for wide screens
- Unit tests for statistics aggregation

## Setup

### Prerequisites
- Flutter SDK ^3.22.0
- Dart ^3.8.0
- Firebase project with Auth + Firestore enabled

### Installation

```bash
# Clone the repository
git clone https://github.com/zubairrazzaq555-commits/halqa-report-app.git
cd halqa-report-app

# Install dependencies
flutter pub get

# Configure Firebase (replace with your Firebase project)
# Option 1: FlutterFire CLI
dart run flutterfire_cli:flutterfire configure

# Option 2: Manual - add google-services.json (Android) and GoogleService-Info.plist (iOS)

# Run the app
flutter run
```

### Firestore Collections

| Collection | Document ID | Key Fields |
|-----------|-------------|------------|
| `users` | Firebase Auth UID | `name`, `role`, `halqa_id` |
| `circles` | Circle ID | `name`, `halqa_id`, `access_code`, `last_login` |
| `reports` | `{circleId}_{monthYear}` | `circle_id`, `halqa_id`, `month_year`, `status`, `manpower`, `activities`, `statistics`, `comments` |

### Firestore Indexes

A composite index is required for the Nazim reports query:
```
Collection: reports
Fields: halqa_id (ASC), month_year (ASC)
```

## Testing

```bash
# Run unit tests
flutter test

# Run specific test
flutter test test/features/nazim_dashboard/statistics_test.dart
```

## Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management |
| `go_router` | Navigation & routing |
| `google_fonts` | Typography (Inter, Noto Nastaliq Urdu) |
| `firebase_core` | Firebase initialization |
| `firebase_auth` | Email/password authentication |
| `cloud_firestore` | Database |
| `shared_preferences` | Local session persistence |
| `responsive_builder` | Responsive layouts |
| `flutter_svg` | SVG icon support |
| `pdf` | PDF document generation |
| `printing` | PDF preview/print/share |
| `csv` | CSV file generation |
| `path_provider` | File system paths |
| `share_plus` | Native share sheet |

## Design

- **Primary Color:** `#0A5C36` (Forest Green)
- **Background:** `#F5F7FA` (Light Gray)
- **Cards:** `#FFFFFF` (White)
- **Typography:** Inter (via Google Fonts)
- **Min touch target:** 52px
- **Border radius:** 8-12px

## License

This project is private and proprietary.

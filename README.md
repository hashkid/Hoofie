# Hoofie

Hoofie is a SwiftUI + SwiftData reference implementation for an offline-first farrier scheduling and analytics app. The project targets iOS 17 and ships with:

- A rich SwiftData model for clients, horses, appointments, template messages, and user settings.
- Feature-oriented SwiftUI views covering dashboard, calendar, clients, horses, appointments, analytics, settings, and onboarding.
- Shared UI components that embody the Hoofie brand language (gradient accents, rounded cards, and tactile buttons).
- Local notification scaffolding, CSV/PDF export services, cycle management utilities, and demo data seeding for previews and first-run experience.

## Project layout

```
Hoofie/
├── HoofieApp/          # SwiftUI application sources grouped by feature
├── Resources/          # Asset catalog placeholder including the Hoofie icon source
└── README.md           # Project overview and getting started notes
```

Each feature folder encapsulates views, view models, and supporting utilities for a single area of the app. Shared UI elements and cross-cutting services live in dedicated folders to keep the codebase modular.

## Getting started

1. Open **Hoofie.xcodeproj** (or create a new SwiftUI iOS 17 project pointing at the `HoofieApp` sources).
2. Ensure the deployment target is iOS 17.0 and Swift language version is 5.10.
3. Add the `Resources/Assets.xcassets` catalog to your Xcode project and assign the Hoofie app icon.
4. Build and run on an iOS 17+ simulator or device. The app seeds demo data on first launch so you can explore the dashboard, calendar, and analytics without manual setup.

## Testing ideas

- Add unit tests for `CycleService` and `AnalyticsService` computations.
- Expand UI tests around appointment creation, completion, and drag-to-reschedule once gesture support is added.
- Verify CSV exports by invoking the actions in Settings and inspecting the printed byte counts in Xcode’s console.

## Licensing

This repository is provided as a reference implementation. Adapt and extend for your own barn or farrier workflow.

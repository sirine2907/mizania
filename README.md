# Mizania

A budget app made for how money works in Tunisia. Your month doesn't start on the 1st, it starts on payday, so Mizania counts from one salary to the next and tells you what you can still spend each day until the next one.

Amounts are in dinars with 3 decimals (`1 245,500 DT`), and the categories are the ones I actually spend on: café, louage, marché, STEG, recharge...

| Onboarding | Home | Quick add |
| :---: | :---: | :---: |
| <img src="docs/screenshots/onboarding.png" width="240" alt="Onboarding, payday step" /> | <img src="docs/screenshots/home.png" width="240" alt="Home screen" /> | <img src="docs/screenshots/quick-add.png" width="240" alt="Quick add screen" /> |

Next to my Figma design:

| Figma | Flutter app (Android) |
| :---: | :---: |
| <img src="docs/screenshots/home-figma.png" width="240" alt="Home screen in Figma" /> | <img src="docs/screenshots/home.png" width="240" alt="Home screen running on Android" /> |

## What's done

- **Onboarding** in 3 steps: your name, your payday and net salary, and a daily reminder
- **Home**
  - "Left this month" card: what's left, % spent, days until payday and a daily budget
  - The 3 categories you use most, as shortcuts to add an expense
  - Today's transactions with the day's total, swipe one to delete it (with undo)
  - Updates by itself as soon as something is saved
- **Quick add**: a keypad made for millimes, expense or income, category, a note and the date
- **Daily reminder** notification at the time you picked
- Everything is saved on the phone (SQLite), nothing leaves it

Still to build from the Figma file: budgets, seasonal budgets (Ramadan, Aïd, rentrée...), stats, kredi, savings goals and settings.

## How the month works

- The pay month runs from one payday (included) to the next one. A payday on the 31st falls on the last day of shorter months.
- Left this month = salary + extra income logged this month − expenses this month.
- Daily budget = what's left ÷ days until payday, rounded down to 10 millimes.
- Money is always stored in millimes (`int`), never as a `double`, so there are no rounding surprises.

## Design system

Everything comes from the Design System page of the Figma file:

- **Colors**: the Figma color variables (`brand/*`, `neutral/*`, `tint/*`) are in `lib/core/theme/app_colors.dart`
- **Typography**: the Outfit text styles (H1, H2, Amount XL/L, Body, Label, Caption) are in `lib/core/theme/app_text_styles.dart`
- **Components**: Button, Category Chip, Progress Bar, Transaction Row, Bottom Nav and the toggle are in `lib/core/widgets/`

## Architecture

Clean Architecture split by feature, with BLoC/Cubit for state, drift for the database and get_it for dependency injection.

```
lib/
├── core/
│   ├── database/       drift tables and the default categories
│   ├── notifications/  daily reminder
│   ├── theme/          colors, Outfit text styles, ThemeData
│   ├── utils/          dinar formatting
│   └── widgets/        design system components
├── features/
│   ├── profile/        name, payday, salary, pay month maths
│   ├── transactions/   expenses and income, Quick add
│   ├── home/           the overview and its bloc
│   └── onboarding/     the 3 first-launch steps
├── injection_container.dart
├── app.dart            onboarding or Home
└── main.dart
```

Each feature has `data/` (drift data sources, repository implementations), `domain/` (entities, repository contracts, use cases) and `presentation/` (blocs, pages, widgets) when it needs them.

## Run it

```bash
flutter pub get
flutter run
```

After changing the database tables:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Tests (unit, bloc, widget and an in-memory database):

```bash
flutter test
```

The screenshot tests render each screen at the Figma frame size (390 x 844), with the same data as the Figma frames:

```bash
flutter test test/screenshots --update-goldens
```

## Built with

Flutter 3.38 · flutter_bloc · drift · get_it · flutter_local_notifications · equatable · intl · rxdart · flutter_svg

The Outfit font is under the SIL Open Font License (`assets/fonts/OFL.txt`).

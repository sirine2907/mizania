# Mizania

A budget app made for how money works in Tunisia. Your month doesn't start on the 1st, it starts on payday, so Mizania counts from one salary to the next and tells you what you can still spend each day until the next one.

Amounts are in dinars with 3 decimals (`1 245,500 DT`), and the categories are the ones I actually spend on: café, louage, marché, recharge...

| Figma design | Flutter app (Android) |
| :---: | :---: |
| <img src="docs/screenshots/home-figma.png" width="280" alt="Home screen in Figma" /> | <img src="docs/screenshots/home.png" width="280" alt="Home screen running on Android" /> |

## What's done

- **Home screen**, built from my Figma design
  - Greeting, today's date and the avatar
  - "Left this month" card: what's left, % of the salary spent, days until payday and a daily budget
  - Quick category chips
  - Today's transactions with the day's total
  - Bottom nav with the gradient add button

The other screens (quick add, budgets, seasonal budgets, stats, kredi, savings goals, settings) are designed in Figma and come next. For now the home screen runs on sample data.

## Design system

Everything comes from the Design System page of the Figma file:

- **Colors**: the Figma color variables (`brand/*`, `neutral/*`, `tint/*`) are in `lib/core/theme/app_colors.dart`
- **Typography**: the Outfit text styles (H1, H2, Amount XL/L, Body, Label, Caption) are in `lib/core/theme/app_text_styles.dart`
- **Components**: Progress Bar, Category Chip, Transaction Row and Bottom Nav are in `lib/core/widgets/`

## Architecture

Clean Architecture split by feature, with BLoC for state and get_it for dependency injection.

```
lib/
├── core/
│   ├── theme/          colors, Outfit text styles, ThemeData
│   ├── utils/          dinar formatting
│   └── widgets/        design system components
├── features/
│   └── home/
│       ├── data/           models, local data source, repository impl
│       ├── domain/         entities, repository contract, use case
│       └── presentation/   HomeBloc, page, widgets
├── injection_container.dart
├── app.dart
└── main.dart
```

Money is always stored in millimes (`int`), never as a `double`, so there are no rounding surprises.

## Run it

```bash
flutter pub get
flutter run
```

Tests:

```bash
flutter test
```

The screenshot test renders the home screen at the Figma frame size (390 x 844):

```bash
flutter test test/screenshots --update-goldens
```

## Built with

Flutter 3.38 · flutter_bloc · get_it · equatable · intl · flutter_svg

The Outfit font is under the SIL Open Font License (`assets/fonts/OFL.txt`).

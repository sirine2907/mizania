# Mizania

A budget app made for how money works in Tunisia. Your month doesn't start on the 1st, it starts on payday, so Mizania counts from one salary to the next and tells you what you can still spend each day until the next one.

Amounts are in dinars with 3 decimals (`1 245,500 DT`), and the categories are the ones I actually spend on: café, louage, marché, STEG, recharge...

| Home | Quick add | Budgets |
| :---: | :---: | :---: |
| <img src="docs/screenshots/home.png" width="240" alt="Home screen" /> | <img src="docs/screenshots/quick-add.png" width="240" alt="Quick add screen" /> | <img src="docs/screenshots/budgets.png" width="240" alt="Budgets screen" /> |

| Stats | Seasonal | Savings goals |
| :---: | :---: | :---: |
| <img src="docs/screenshots/stats.png" width="240" alt="Stats screen" /> | <img src="docs/screenshots/seasonal.png" width="240" alt="Seasonal budgets screen" /> | <img src="docs/screenshots/goals.png" width="240" alt="Savings goals screen" /> |

| Kredi | Me | Onboarding |
| :---: | :---: | :---: |
| <img src="docs/screenshots/kredi.png" width="240" alt="Kredi screen" /> | <img src="docs/screenshots/me.png" width="240" alt="Me screen" /> | <img src="docs/screenshots/onboarding.png" width="240" alt="Onboarding, payday step" /> |

Next to my Figma design:

| Figma | Flutter app (Android) |
| :---: | :---: |
| <img src="docs/screenshots/home-figma.png" width="240" alt="Home screen in Figma" /> | <img src="docs/screenshots/home-android.png" width="240" alt="Home screen running on Android" /> |

## Features

- **Onboarding** in 3 steps: your name, your payday and net salary, and a daily reminder
- **Home**
  - "Left this month" card: what's left, % spent, days until payday and a daily budget
  - The 3 categories you use most, as shortcuts to add an expense
  - Today's transactions: tap one to edit it, swipe it to delete it (with undo)
  - "All of this month" lists every transaction of the pay month by day, and older months too
- **Quick add**: a keypad made for millimes, expense or income, category, a note and the date. The same screen edits an existing transaction
- **Budgets**: a monthly limit per category that starts again on payday. A card turns yellow from 80% and coral once it's over
- **Stats**: spending per week, pay month or year, compared with the period before, and a donut of where it went. Tap a bar to look at that period
- **Seasonal budgets**: put money aside for the months that cost more, like Ramadan, Aïd, the rentrée or summer weddings
- **Savings goals**: a target and a deadline, a ring that fills up, and a 🎉 when it's reached (with how many months early)
- **Kredi**: who owes me and who I owe, with "Mark paid" and no awkward reminders
- **Me**: name, payday, salary, reminder time and a saving streak (pay months in a row that ended with money left)
- **Backup & export**: save everything to a file (Drive, email...), restore it on a new phone, or export the transactions as a CSV for Excel or Google Sheets
- **Daily reminder** notification at the time you picked
- Everything is saved on the phone (SQLite), nothing leaves it unless you export it

## How the month works

- The pay month runs from one payday (included) to the next one. A payday on the 31st falls on the last day of shorter months.
- Left this month = salary + extra income logged this month − expenses this month.
- Daily budget = what's left ÷ days until payday, rounded down to 10 millimes.
- Budgets count only the expenses since the last payday. Stats name a pay month after the month most of its days are in.
- Money put in a savings goal or a seasonal budget isn't counted as spending.
- Money is always stored in millimes (`int`), never as a `double`, so there are no rounding surprises.

## Design system

Everything comes from the Design System page of the Figma file:

- **Colors**: the Figma color variables (`brand/*`, `neutral/*`, `tint/*`) are in `lib/core/theme/app_colors.dart`
- **Typography**: the Outfit text styles (H1, H2, Amount XL/L, Body, Label, Caption) are in `lib/core/theme/app_text_styles.dart`
- **Components**: Button, Category Chip, Progress Bar, Progress Ring, Transaction Row, Bottom Nav, the toggles and the settings rows are in `lib/core/widgets/`

The app icon is drawn in Flutter too, with the same gradient and font (`tool/app_icon`).

## Architecture

Clean Architecture split by feature, with BLoC/Cubit for state, drift for the database and get_it for dependency injection.

```
lib/
├── core/
│   ├── database/       drift tables, migrations and the default categories
│   ├── files/          share sheet and file picker
│   ├── notifications/  daily reminder
│   ├── theme/          colors, Outfit text styles, ThemeData
│   ├── utils/          dinar and date formatting
│   └── widgets/        design system components
├── features/
│   ├── onboarding/     the 3 first-launch steps
│   ├── shell/          the 4 tabs and the bottom nav
│   ├── profile/        name, payday, salary, pay month maths
│   ├── transactions/   expenses and income, Quick add, month history
│   ├── home/           the overview and its bloc
│   ├── budgets/        monthly limits per category
│   ├── stats/          spending per period and per category
│   ├── savings/        savings goals and seasonal budgets
│   ├── kredi/          who owes who
│   ├── settings/       the Me tab and the saving streak
│   └── backup/         backup, restore and CSV export
├── injection_container.dart
├── app.dart            onboarding or the tabs
└── main.dart
```

Each feature has `data/` (drift data sources, repository implementations), `domain/` (entities, repository contracts, use cases) and `presentation/` (blocs, pages, widgets) when it needs them.

The database is on version 4. Each new table comes with a migration, so a phone that already has the app keeps its data when it updates (`test/core/database/migration_test.dart`).

## Run it

```bash
flutter pub get
flutter run
```

After changing the database tables:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Tests (unit, bloc, widget, an in-memory database and a migration test):

```bash
flutter test
```

The screenshot tests render each screen at the Figma frame size (390 x 844), with the same data as the Figma frames:

```bash
flutter test test/screenshots --update-goldens
```

## Release build

Release builds are signed with an upload key kept out of git. Make one once (keep the file and the passwords somewhere safe, Google Play needs the same key for every update):

```bash
keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then copy `android/key.properties.example` to `android/key.properties`, fill in the passwords, and build:

```bash
flutter build appbundle --release
```

Without `key.properties` the release build is signed with the debug key: fine to try on a phone, but the Play Store won't take it.

## Built with

Flutter 3.38 · flutter_bloc · drift · get_it · rxdart · flutter_local_notifications · share_plus · file_picker · path_provider · equatable · intl · flutter_svg

The Outfit font is under the SIL Open Font License (`assets/fonts/OFL.txt`).

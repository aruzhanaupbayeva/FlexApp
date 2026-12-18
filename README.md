# FlexApp 🏋️

Mobile app for the **Flex Fitness Club**, built with Flutter.
Members browse workouts, book classes, enter the club by scanning a QR code
and instantly see their locker number.

## Features

| Area | What is done |
|---|---|
| Screens | Onboarding → Login / Sign up → Home, Schedule, Profile (bottom navigation) → Class details → Confirm booking → Payment (demo) → Success, Membership plans, My bookings, QR scanner |
| Design | Made from my own Figma prototype: dark theme, purple accent, photos of classes and trainers |
| State management | Provider (`ChangeNotifier`), one `MultiProvider` store in `main.dart` |
| Multi-screen sync | Book a workout on *Details* → the badge on *Home* updates at once |
| REST API | `http` package, `FitnessClass.fromJson` with `(json['price'] as num).toDouble()` |
| UI states | Loading spinner → workouts list → error screen with **Retry** |
| Animations | Hero animation (class photo → details header), onboarding PageView carousel, pull-to-refresh |
| Offline | Theme, user, bookings, favorites and locker are saved on disk and survive *kill & restart* |
| QR check-in | Scan the club QR → app gets lockers from the API → shows your locker number |
| Secure storage | Member card number is encrypted with `flutter_secure_storage` (Keychain / KeyStore) |
| Deep link | `narxoz://store/product/<id>` opens a workout |
| Search | Real-time search with 400 ms debounce |
| Branding | Custom app icon and splash screen (`flutter_native_splash`) |

## Screenshots

| Home | Class details | Schedule | Profile |
|---|---|---|---|
| ![Home](docs/screenshots/home.png) | ![Class details](docs/screenshots/details.png) | ![Schedule](docs/screenshots/schedule.png) | ![Profile](docs/screenshots/profile.png) |

## Project structure

```
lib/
├── main.dart              # loads saved data before runApp(), creates providers
├── models/                # FitnessClass, Trainer, MembershipPlan, Booking, Locker, PaymentRequest
├── providers/             # Theme, User, Classes, Bookings, Favorites, CheckIn
├── router/                # GoRouter: routes + redirect to registration
├── screens/               # onboarding, login, home, schedule, details, booking, payment, ...
├── services/              # ApiService, StorageService, SecureStorageService
├── theme/                 # light & dark themes
├── utils/                 # date formatting
└── widgets/               # class / trainer / plan cards, network image, badge, error view
```

## REST API

Data lives in [`db.json`](db.json) and is served as a REST API by
[My JSON Server](https://my-json-server.typicode.com/aruzhanaupbayeva/FlexApp):

- `GET /classes` — workouts
- `GET /classes/:id` — one workout
- `GET /trainers` — trainers
- `GET /memberships` — membership plans
- `GET /lockers` — lockers in the changing room

If that server is not reachable, the app reads the same `db.json` from GitHub.

## Run

```bash
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
flutter run
```

## Demo tips

**QR check-in.** Open [`docs/checkin_qr.png`](docs/checkin_qr.png) on a phone and show it to the camera
(the code inside is `FLEXAPP-CHECKIN-CLUB1`). On a laptop use an Android Emulator with
*Camera → Back: Webcam0* in the AVD settings. Without a camera, tap **Enter code manually**.

![Check-in QR](docs/checkin_qr.png)

**Deep link (Android emulator):**

```bash
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/3"
```

**Deep link (iOS simulator):**

```bash
xcrun simctl openurl booted "narxoz://store/product/3"
```

**Kill & restart test.** Book a workout, switch the theme, check in → close the app
completely → open again: everything is still there.

## Tests

```bash
flutter test
```

## Credits

Photos of classes and trainers: [Unsplash](https://unsplash.com) (free Unsplash License).
Payment screen is a demo: no real payment is made.

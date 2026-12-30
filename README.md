# WasteBox

Clean, simple full-stack smart waste tracking and recycling application built with **Flutter / Dart**, **React.js**, and **Node.js**.

## UI Preview

![WasteBox Mobile Home Mockup](assets/screenshots/02-wastebox-home-mockup.jpg)

*(Illustrative green-and-white design preview. The Flutter app computes live totals from its data store.)*

## Features

### Flutter & Dart Mobile / Web App (`Source-Code/`)
- **App Flow**: `Splash Screen` → `Login` / `Sign Up` → 5-tab app shell (**Home**, **Search**, **Categories**, **Quiz**, **Profile**).
- **Splash Screen**: Clean green-and-white intro screen featuring the **WasteBox** logo, application name, waste-category icons, and a **Get Started** button.
- **Login Screen**: Email and password inputs with validation, password visibility toggle, **Login** button, and **Sign Up** navigation link (demo-mode local validation).
- **Sign Up Screen**: Dedicated registration screen with **Name**, **Email**, **Password**, and **Confirm Password** fields (including matching-password validation and visibility toggles). After sign up, the Home dashboard greets the user by name.
- **Green & White Material 3 Design**: Pure white surfaces (`#FFFFFF`), eco-green primary (`#1E8449`), soft mint tints (`#ECF8F0`), and hairline green borders (`#D4EBD9`).
- **Bottom Navigation (5 Tabs)**:
  - **Home**: Personalized **Welcome** message, green **WasteBox Message** banner (**Report waste** / **View bins**), live **Search bar**, **Waste Categories**, **Quick Eco Quiz** card, 2×2 metrics grid, and **Daily Eco Tips** preview (with **See all** link to `DailyTipsScreen`).
  - **Search**: Searchable waste items catalog (`Source-Code/lib/data/waste_items.dart`) for **paper**, **plastic**, **food**, **batteries**, cans, bulbs, and more — showing the right bin, disposal badge (**Recyclable** / **Compostable** / **Hazardous**), disposal tip bottom sheet, quick filter chips, and matching smart bins.
  - **Categories**: Three main waste categories — **Wet Waste** (Green Bin • Compostable), **Dry Waste** (Blue Bin • Recyclable), and **Hazardous Waste** (Red Bin • Handle Safely). Tapping any category opens `CategoryDetailScreen` showing every item with a simple description and disposal tip (**Vegetable Peels**, **Fruit Waste**, **Leftover Food** under **Wet Waste**; **Paper**, **Cardboard**, **Plastic Bottles**, **Glass** under **Dry Waste**; **Batteries**, **Expired Medicines**, **Paint & Chemicals**, **CFL & LED Bulbs**, **E-Waste & Chargers**, **Aerosol & Spray Cans** under **Hazardous Waste**).
  - **Item Detail Screen** (`ItemDetailScreen`): Selecting any waste item from **Search** or **Categories** displays its **name**, visual preview (**image** support via optional `imageAsset` with distinct Material icon artwork fallback), **waste category** & target bin badge, simple description, numbered **Disposal Instructions**, and eco tip.
  - **Quiz**: Interactive 6-question multiple-choice **Eco Quiz** pulling items from `kWasteItemsCatalog` (`Vegetable Peels`, `Plastic Bottles`, `Batteries`, `Leftover Food`, `Glass`, `Expired Medicines`) where users identify **Wet Waste**, **Dry Waste**, or **Hazardous Waste**, with progress bar, instant feedback tips, a results screen displaying **Quiz Score**, **Correct Answers**, **Wrong Answers**, item-by-item **Answer Review**, and a **Try Again** button.
  - **Profile**: Displays user **name**, **email**, **Completed Quizzes** count, **Best Score**, **Average Score**, a **Progress & Activities** card with circular **Overall Eco Progress** ring and linear progress bars (**Quiz Accuracy**, **Quizzes Completed**, **Daily Eco Tips Done**, **Categories Explored**), an **Eco Badges** section (**First Quiz**, **Quiz Master**, **Segregation Learner**, **Category Explorer**, **Eco Habit Starter**), persisted **Quiz Scores** history (`QuizResult` saved via `shared_preferences`), bin/pickup counts, shortcuts to **Report Waste**, **Daily Eco Tips**, and **Segregation Guide**, and **Log Out**.
  - **Daily Eco Tips Page** (`DailyTipsScreen`): Dedicated page with a **Tip of the Day** banner and progress bar (`done / total`), category filter chips (**All**, **Wet Waste**, **Dry Waste**, **Hazardous Waste**, **Recycling**), and 10 simple waste management & recycling tips users can check off (persisted and synced with Profile progress).
- **Smart Bins Screen**: Filter bins by status (`All`, `Empty`, `Half`, `Full`), inspect fill levels, and mark bins empty.
- **Report Waste Screen**: Icon-labeled waste-type chips, fill-level slider, optional pickup request toggle, and local persistence.
- **Segregation Guide**: Quick visual reference for sorting Organic, Plastic, Paper, and E-Waste.

### Node.js + Express + MongoDB Backend (`backend/`)
- REST API powered by **Mongoose / MongoDB** with explicit collections for **`users`**, **`waste_items`**, **`quiz_questions`**, and **`quiz_results`** (plus automatic fallback to `backend/data/db.json` when `MONGODB_URI` is not set).
- Built-in **Auth** (`/api/auth/register`, `/api/auth/login`, `/api/auth/me` with salted `scryptSync` password hashing), **Waste Categories** (`/api/categories`), searchable **Waste Items** (`/api/items`), **Quizzes & Score Grading** (`/api/quizzes`, `/api/quizzes/submit`, `/api/quizzes/results`), plus **Smart Bins**, **Pickups**, **Stats**, and **Health**.

### React.js + Vite Web Admin (`web-admin/`)
- Responsive green-and-white tabbed admin dashboard connected to the Node.js API via Vite `/api` proxy.
- **Overview**, **Users** (view/search registered users), **Waste Items** (search, filter, add/edit/delete), **Categories** (add/edit/delete), **Quiz Questions** (add/edit/delete with correct answers), and **Bins & Pickups**.

## Project Structure

```text
wastebox/
├── .vscode/          # VS Code settings, recommended extensions, tasks, and launch configs
├── Source-Code/      # Flutter & Dart app (Android + Web)
│   └── lib/
│       ├── core/     # API endpoint constants (api_config.dart)
│       ├── data/     # Waste items, daily tips & eco badges (waste_items.dart, daily_tips.dart, badges.dart)
│       ├── models/   # WasteBin, PickupRequest & QuizResult models
│       ├── screens/  # Splash, Login, SignUp, Dashboard, Search, Categories, CategoryDetail, ItemDetail, Quiz, DailyTips, Profile, Bins, Report, Guide
│       ├── services/ # HTTP/HTTPS API client & local persistence (wastebox_api_client.dart, wastebox_service.dart)
│       ├── theme/    # Green & white Material 3 AppTheme
│       └── widgets/  # WasteBoxLogo, WasteIconBadge, ActivityProgressTile, EcoBadgeCard, StatCard, BinCard
├── backend/          # Node.js + Express + MongoDB REST API
│   ├── data/         # Local JSON fallback seed store (db.json)
│   └── src/          # Server, config, db/ (Mongoose + seed), models/, and routes/
├── web-admin/        # React.js + Vite web admin dashboard
│   └── src/          # App, API wrapper, styles, and dashboard components
├── assets/           # Screenshots and UI design previews
├── apk/              # Release APKs
└── setup/            # Template setup scripts and workflow docs
```

## Prerequisites

Make sure these tools are installed and available on your `PATH`:

- **Node.js** (v18+ recommended, includes `npm`)
- **Flutter SDK** (includes **Dart**)
- **VS Code** with the recommended extensions (`.vscode/extensions.json`)

## Quick Start

### 1. Start the Node.js Backend API

```powershell
cd backend
npm install
copy .env.example .env   # optional: set MONGODB_URI for MongoDB
npm run seed             # optional: create & seed MongoDB collections
npm run dev
```

Runs at `http://localhost:5000` (health check: `http://localhost:5000/api/health`).

### 2. Start the React.js Web Admin Dashboard

Open a second terminal:

```powershell
cd web-admin
npm install
npm run dev
```

Runs at `http://localhost:5173` and proxies `/api` requests to `http://localhost:5000`.

### 3. Run the Flutter / Dart App

Open a third terminal:

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
```

For Android devices/emulators, run `flutter run` inside `Source-Code/`.

> **Backend Sync (HTTP / HTTPS):** The Flutter app now includes a zero-dependency API client (`Source-Code/lib/services/wastebox_api_client.dart`) using `dart:io` on Android/desktop with automatic offline fallback via `shared_preferences` (and graceful stub on Web — run `flutter pub add http` if you want live browser HTTP calls). Pass your HTTPS or local backend URL at runtime:
>
> ```powershell
> # Android emulator -> local Node.js backend
> flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api
>
> # Production / deployed HTTPS backend
> flutter run --dart-define=API_BASE_URL=https://your-api.example.com/api
> ```

## Backend API Endpoints

| Method | Path | Description |
|---|---|---|
| `GET` | `/api/health` | Health check |
| `GET` | `/api/stats` | Summary metrics (total/full bins, avg fill, pickups, recyclables) |
| `POST` | `/api/auth/register` | Register user (`name`, `email`, `password`, optional `confirmPassword`) |
| `POST` | `/api/auth/login` | Login user (`email`, `password`) and return session token |
| `POST` | `/api/auth/logout` | Invalidate the active Bearer session token |
| `GET` | `/api/auth/users` | List registered users (sanitized for admin) |
| `GET` | `/api/auth/me` | Fetch authenticated user (`Authorization: Bearer <token>`) |
| `GET` | `/api/categories` | List `Wet Waste`, `Dry Waste`, and `Hazardous Waste` |
| `GET` | `/api/categories/:id` | Get category details and matching items (`wet`, `dry`, `hazardous`) |
| `POST` | `/api/categories` | Add a new waste category |
| `PATCH` | `/api/categories/:id` | Update a waste category |
| `DELETE` | `/api/categories/:id` | Delete a waste category |
| `GET` | `/api/items?q=&category=` | Search waste items catalog |
| `GET` | `/api/items/:id` | Get item details and disposal instructions |
| `POST` | `/api/items` | Add a new waste item |
| `PATCH` | `/api/items/:id` | Update a waste item |
| `DELETE` | `/api/items/:id` | Delete a waste item |
| `GET` | `/api/quizzes` | List waste-category quiz questions (`?includeAnswers=true` for admin) |
| `POST` | `/api/quizzes` | Add a quiz question |
| `PATCH` | `/api/quizzes/:id` | Update a quiz question |
| `DELETE` | `/api/quizzes/:id` | Delete a quiz question |
| `POST` | `/api/quizzes/submit` | Submit & grade quiz answers, returning score, review & saved result |
| `GET` | `/api/quizzes/results` | Retrieve saved quiz scores and summary stats |
| `GET` | `/api/bins` | List bins (`?status=Full&wasteType=Plastic`) |
| `POST` | `/api/bins` | Create a smart bin |
| `PATCH` | `/api/bins/:id` | Update bin details or fill level |
| `DELETE` | `/api/bins/:id` | Delete a smart bin |
| `GET` | `/api/pickups` | List pickup requests |
| `POST` | `/api/pickups` | Create a pickup request |
| `PATCH` | `/api/pickups/:id` | Update pickup status |
| `DELETE` | `/api/pickups/:id` | Delete a pickup request |

## VS Code Setup

Open this folder in VS Code (`code .`):

- **Terminal → Run Task...** to install/start the backend, React dashboard, Flutter web app, or analyzer/tests (`.vscode/tasks.json`).
- **Run and Debug (`F5`)** to launch the Node.js backend or Flutter app (`.vscode/launch.json`).

## Notes

- Static validation was performed on all JSON configuration files. `node`, `npm`, `flutter`, and `dart` were not installed on the generation machine, so run `npm install`, `flutter pub get`, `flutter analyze`, and `flutter test` locally after installing the SDKs.

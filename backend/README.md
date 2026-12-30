# WasteBox Backend (Node.js + Express)

Simple REST API for **WasteBox** covering user registration & login, waste categories, searchable waste items, quizzes & score history, smart bins, and pickup requests. Supports **MongoDB (Mongoose)** with automatic fallback to a local JSON file (`data/db.json`) when `MONGODB_URI` is not set.

## MongoDB Collections

When `MONGODB_URI` is configured in `backend/.env`, Mongoose connects and creates/seeds these collections:

| Collection | Model File | Description |
|---|---|---|
| `users` | `src/models/user.model.js` | Registered users (`name`, unique `email`, salted `passwordHash`) |
| `waste_items` | `src/models/waste_item.model.js` | Waste items across `wet`, `dry`, and `hazardous` categories |
| `quiz_questions` | `src/models/quiz_question.model.js` | Multiple-choice waste-category quiz questions |
| `quiz_results` | `src/models/quiz_result.model.js` | Saved quiz scores, wrong counts, percentages & timestamps |

## Run

```powershell
cd backend
npm install
copy .env.example .env   # set MONGODB_URI to your local or Atlas MongoDB URL
npm run seed             # optional: explicitly create & seed collections
npm run dev
```

Default URL: `http://localhost:5000` (`GET /api/health` shows `"database": "mongodb"` or `"json"`).

## API Endpoints

### Health & Stats
| Method | Path | Description |
|---|---|---|
| `GET` | `/api/health` | Health check |
| `GET` | `/api/stats` | Summary metrics |

### Authentication (Registration & Login)
| Method | Path | Description |
|---|---|---|
| `POST` | `/api/auth/register` | Register a user (`name`, `email`, `password`, optional `confirmPassword`). Returns `{ user, token }`. |
| `POST` | `/api/auth/login` | Login with `email` and `password`. Returns `{ user, token }`. |
| `GET` | `/api/auth/users` | List registered users (sanitized, for admin dashboard) |
| `GET` | `/api/auth/me` | Fetch current user via `Authorization: Bearer <token>`. |

Passwords are salted and hashed with Node's built-in `crypto.scryptSync`.

### Waste Categories
| Method | Path | Description |
|---|---|---|
| `GET` | `/api/categories` | List `Wet Waste`, `Dry Waste`, and `Hazardous Waste` with item counts |
| `GET` | `/api/categories/:id` | Get one category (`wet`, `dry`, `hazardous`) with its items |
| `POST` | `/api/categories` | Create a new waste category |
| `PATCH` | `/api/categories/:id` | Update a waste category |
| `DELETE` | `/api/categories/:id` | Delete a waste category |

### Waste Items
| Method | Path | Description |
|---|---|---|
| `GET` | `/api/items?q=paper&category=dry` | Search waste items by keyword or category |
| `GET` | `/api/items/:id` | Get one waste item with disposal instructions & tip |
| `POST` | `/api/items` | Add a new waste item |
| `PATCH` | `/api/items/:id` | Update a waste item |
| `DELETE` | `/api/items/:id` | Delete a waste item |

### Quizzes & Scores
| Method | Path | Description |
|---|---|---|
| `GET` | `/api/quizzes` | List quiz questions & choices (`?includeAnswers=true` for admin) |
| `POST` | `/api/quizzes` | Add a quiz question |
| `PATCH` | `/api/quizzes/:id` | Update a quiz question |
| `DELETE` | `/api/quizzes/:id` | Delete a quiz question |
| `POST` | `/api/quizzes/submit` | Grade `{ answers: [{ questionId, selectedCategory }], userId? }`, return score & review, and save result |
| `GET` | `/api/quizzes/results?userId=...` | List saved quiz results and summary (`completedQuizzes`, `bestScore`, `averagePercentage`) |

### Smart Bins & Pickups
| Method | Path | Description |
|---|---|---|
| `GET` | `/api/bins` | List bins (`?status=Full&wasteType=Plastic`) |
| `POST` | `/api/bins` | Create a waste bin |
| `PATCH` | `/api/bins/:id` | Update a waste bin |
| `DELETE` | `/api/bins/:id` | Delete a waste bin |
| `GET` | `/api/pickups` | List pickup requests |
| `POST` | `/api/pickups` | Create a pickup request |
| `PATCH` | `/api/pickups/:id` | Update pickup status |
| `DELETE` | `/api/pickups/:id` | Delete pickup request |

# WasteBox Backend (Node.js + Express)

Simple REST API for **WasteBox** covering user registration & login, waste categories, searchable waste items, quizzes & score history, smart bins, and pickup requests. Backed by a local JSON file (`data/db.json`) so no external database setup is required.

## Run

```powershell
cd backend
npm install
npm run dev
```

Default URL: `http://localhost:5000`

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
| `GET` | `/api/auth/me` | Fetch current user via `Authorization: Bearer <token>`. |

Passwords are salted and hashed with Node's built-in `crypto.scryptSync`.

### Waste Categories
| Method | Path | Description |
|---|---|---|
| `GET` | `/api/categories` | List `Wet Waste`, `Dry Waste`, and `Hazardous Waste` with item counts |
| `GET` | `/api/categories/:id` | Get one category (`wet`, `dry`, `hazardous`) with its items |

### Waste Items
| Method | Path | Description |
|---|---|---|
| `GET` | `/api/items?q=paper&category=dry` | Search waste items by keyword or category |
| `GET` | `/api/items/:id` | Get one waste item with disposal instructions & tip |
| `POST` | `/api/items` | Add a new waste item |

### Quizzes & Scores
| Method | Path | Description |
|---|---|---|
| `GET` | `/api/quizzes` | List quiz questions & choices (without revealing answers) |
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

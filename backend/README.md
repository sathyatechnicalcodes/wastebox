# WasteBox Backend (Node.js + Express)

Simple REST API backed by a local JSON file (`data/db.json`) so no external database is required to get started.

## Run

```powershell
cd backend
npm install
npm run dev
```

Default URL: `http://localhost:5000`

## Endpoints

| Method | Path | Description |
|---|---|---|
| `GET` | `/api/health` | Health check |
| `GET` | `/api/stats` | Summary metrics |
| `GET` | `/api/bins` | List bins (`?status=Full&wasteType=Plastic`) |
| `POST` | `/api/bins` | Create a waste bin |
| `PATCH` | `/api/bins/:id` | Update a waste bin |
| `DELETE` | `/api/bins/:id` | Delete a waste bin |
| `GET` | `/api/pickups` | List pickup requests |
| `POST` | `/api/pickups` | Create a pickup request |
| `PATCH` | `/api/pickups/:id` | Update pickup status |
| `DELETE` | `/api/pickups/:id` | Delete pickup request |

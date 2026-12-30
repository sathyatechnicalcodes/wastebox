# WasteBox Web Admin (React.js + Vite)

Green-and-white React.js admin dashboard connected to the Node.js + Express (+ MongoDB) backend API.

## Features

- **Overview**: Live metrics for registered users, waste items, categories, quiz questions, completed quizzes, smart bins, and pickups, plus database mode indicator (`MONGODB` / `JSON`).
- **Users**: View & search registered users (`name`, `email`, `user ID`, joined date).
- **Waste Items**: Search, filter by category, add, edit, and delete waste items.
- **Categories**: View item counts and add, edit, or delete waste categories.
- **Quiz Questions**: View questions with correct answers, and add, edit, or delete quiz questions.
- **Bins & Pickups**: Monitor fill levels, add/empty/delete smart bins, and manage pickup requests.

## Run

```powershell
cd web-admin
npm install
npm run dev
```

Default URL: `http://localhost:5173`

The Vite dev server proxies `/api` requests to `http://localhost:5000`. Make sure `backend/` is running first.

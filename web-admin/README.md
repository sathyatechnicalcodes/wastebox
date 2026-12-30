# WasteBox Web Admin (React.js + Vite)

Admin web dashboard for monitoring smart bins, adding new bins, and managing pickup requests via the Node.js backend API.

## Run

```powershell
cd web-admin
npm install
npm run dev
```

Default URL: `http://localhost:5173`

The Vite dev server proxies `/api` requests to `http://localhost:5000`. Make sure `backend/` is running first.

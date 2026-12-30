export default function Navbar({ onRefresh, loading }) {
  return (
    <header className="navbar">
      <div className="brand">
        <span className="brand-dot" aria-hidden="true" />
        <div>
          <h1>WasteBox</h1>
          <p>Smart Waste Management Dashboard</p>
        </div>
      </div>
      <button className="btn btn-secondary" onClick={onRefresh} disabled={loading}>
        {loading ? 'Refreshing...' : 'Refresh Data'}
      </button>
    </header>
  );
}

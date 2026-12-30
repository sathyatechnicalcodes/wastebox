import { useState } from 'react';

function formatDate(value) {
  if (!value) return '-';
  const parsed = new Date(value);
  return Number.isNaN(parsed.getTime()) ? String(value) : parsed.toLocaleString();
}

export default function UsersPanel({ users }) {
  const [query, setQuery] = useState('');
  const normalized = query.trim().toLowerCase();
  const filtered = normalized
    ? users.filter(
        (u) =>
          u.name.toLowerCase().includes(normalized) ||
          u.email.toLowerCase().includes(normalized)
      )
    : users;

  return (
    <section className="panel">
      <div className="panel-header">
        <h2>Registered Users ({filtered.length})</h2>
        <input
          className="search-input"
          type="search"
          placeholder="Search name or email..."
          value={query}
          onChange={(e) => setQuery(e.target.value)}
        />
      </div>

      {filtered.length === 0 ? (
        <p className="empty-state">
          No registered users yet. Register via <code>POST /api/auth/register</code> to see users here.
        </p>
      ) : (
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Name</th>
                <th>Email</th>
                <th>User ID</th>
                <th>Joined</th>
              </tr>
            </thead>
            <tbody>
              {filtered.map((user) => (
                <tr key={user.id}>
                  <td><strong>{user.name}</strong></td>
                  <td>{user.email}</td>
                  <td className="muted">{user.id}</td>
                  <td className="muted">{formatDate(user.createdAt)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  );
}

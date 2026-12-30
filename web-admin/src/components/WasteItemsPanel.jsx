import { useState } from 'react';

const EMPTY_FORM = {
  name: '',
  categoryId: 'wet',
  description: '',
  tip: '',
  keywords: '',
};

export default function WasteItemsPanel({ items, categories, onCreate, onUpdate, onDelete }) {
  const [query, setQuery] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('all');
  const [editingId, setEditingId] = useState(null);
  const [form, setForm] = useState(EMPTY_FORM);
  const [saving, setSaving] = useState(false);

  const normalized = query.trim().toLowerCase();
  const visibleItems = items.filter((item) => {
    const matchesCategory = categoryFilter === 'all' || item.categoryId === categoryFilter;
    const matchesQuery =
      !normalized ||
      item.name.toLowerCase().includes(normalized) ||
      item.description.toLowerCase().includes(normalized) ||
      (item.keywords || []).some((k) => k.toLowerCase().includes(normalized));
    return matchesCategory && matchesQuery;
  });

  function startEdit(item) {
    setEditingId(item.id);
    setForm({
      name: item.name,
      categoryId: item.categoryId,
      description: item.description || '',
      tip: item.tip || '',
      keywords: (item.keywords || []).join(', '),
    });
  }

  function resetForm() {
    setEditingId(null);
    setForm(EMPTY_FORM);
  }

  async function handleSubmit(event) {
    event.preventDefault();
    if (!form.name.trim()) return;
    setSaving(true);
    try {
      const payload = {
        name: form.name.trim(),
        categoryId: form.categoryId,
        description: form.description.trim(),
        tip: form.tip.trim(),
        keywords: form.keywords
          .split(',')
          .map((k) => k.trim().toLowerCase())
          .filter(Boolean),
      };
      if (editingId) {
        await onUpdate(editingId, payload);
      } else {
        await onCreate(payload);
      }
      resetForm();
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="layout-grid">
      <section className="panel">
        <div className="panel-header">
          <h2>Waste Items ({visibleItems.length})</h2>
          <div className="toolbar">
            <input
              className="search-input"
              type="search"
              placeholder="Search paper, plastic, food..."
              value={query}
              onChange={(e) => setQuery(e.target.value)}
            />
            <select
              value={categoryFilter}
              onChange={(e) => setCategoryFilter(e.target.value)}
              aria-label="Filter waste items by category"
            >
              <option value="all">All Categories</option>
              {categories.map((cat) => (
                <option key={cat.id} value={cat.id}>
                  {cat.name}
                </option>
              ))}
            </select>
          </div>
        </div>

        {visibleItems.length === 0 ? (
          <p className="empty-state">No waste items match your search.</p>
        ) : (
          <div className="table-wrap">
            <table>
              <thead>
                <tr>
                  <th>Item</th>
                  <th>Category</th>
                  <th>Bin</th>
                  <th>Actions</th>
                </tr>
              </thead>
              <tbody>
                {visibleItems.map((item) => (
                  <tr key={item.id}>
                    <td>
                      <strong>{item.name}</strong>
                      <div className="muted">{item.description || item.tip}</div>
                    </td>
                    <td>
                      <span className={`badge cat-${item.categoryId}`}>{item.category}</span>
                    </td>
                    <td>{item.binName}</td>
                    <td className="actions">
                      <button className="btn btn-sm btn-secondary" onClick={() => startEdit(item)}>
                        Edit
                      </button>
                      <button className="btn btn-sm btn-danger" onClick={() => onDelete(item.id)}>
                        Delete
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </section>

      <aside className="panel">
        <h2>{editingId ? 'Edit Waste Item' : 'Add Waste Item'}</h2>
        <form className="bin-form" onSubmit={handleSubmit}>
          <label>
            Item Name
            <input
              type="text"
              placeholder="e.g. Glass Jars"
              value={form.name}
              onChange={(e) => setForm({ ...form, name: e.target.value })}
              required
            />
          </label>
          <label>
            Waste Category
            <select
              value={form.categoryId}
              onChange={(e) => setForm({ ...form, categoryId: e.target.value })}
            >
              {categories.map((cat) => (
                <option key={cat.id} value={cat.id}>
                  {cat.name} ({cat.binName})
                </option>
              ))}
            </select>
          </label>
          <label>
            Description
            <textarea
              rows={3}
              placeholder="Simple item description..."
              value={form.description}
              onChange={(e) => setForm({ ...form, description: e.target.value })}
            />
          </label>
          <label>
            Disposal Tip
            <input
              type="text"
              placeholder="e.g. Rinse before recycling"
              value={form.tip}
              onChange={(e) => setForm({ ...form, tip: e.target.value })}
            />
          </label>
          <label>
            Keywords (comma-separated)
            <input
              type="text"
              placeholder="glass, jar, recycle"
              value={form.keywords}
              onChange={(e) => setForm({ ...form, keywords: e.target.value })}
            />
          </label>
          <div className="actions">
            <button className="btn btn-primary" type="submit" disabled={saving}>
              {saving ? 'Saving...' : editingId ? 'Update Item' : 'Add Item'}
            </button>
            {editingId && (
              <button className="btn" type="button" onClick={resetForm}>
                Cancel
              </button>
            )}
          </div>
        </form>
      </aside>
    </div>
  );
}

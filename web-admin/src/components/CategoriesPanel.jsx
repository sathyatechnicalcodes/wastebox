import { useState } from 'react';

const EMPTY_FORM = {
  name: '',
  binName: '',
  disposalTag: 'Recyclable',
  description: '',
  color: '#1E8449',
};

export default function CategoriesPanel({ categories, onCreate, onUpdate, onDelete }) {
  const [editingId, setEditingId] = useState(null);
  const [form, setForm] = useState(EMPTY_FORM);
  const [saving, setSaving] = useState(false);

  function startEdit(cat) {
    setEditingId(cat.id);
    setForm({
      name: cat.name,
      binName: cat.binName,
      disposalTag: cat.disposalTag || 'Recyclable',
      description: cat.description || '',
      color: cat.color || '#1E8449',
    });
  }

  function resetForm() {
    setEditingId(null);
    setForm(EMPTY_FORM);
  }

  async function handleSubmit(event) {
    event.preventDefault();
    if (!form.name.trim() || !form.binName.trim()) return;
    setSaving(true);
    try {
      const payload = {
        name: form.name.trim(),
        binName: form.binName.trim(),
        disposalTag: form.disposalTag.trim(),
        description: form.description.trim(),
        color: form.color,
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
        <h2>Waste Categories ({categories.length})</h2>
        {categories.length === 0 ? (
          <p className="empty-state">No categories found.</p>
        ) : (
          <div className="card-list">
            {categories.map((cat) => (
              <article className="category-card" key={cat.id}>
                <div className="category-head">
                  <span
                    className="color-dot"
                    style={{ background: cat.color || '#1E8449' }}
                    aria-hidden="true"
                  />
                  <div>
                    <strong>{cat.name}</strong>
                    <div className="muted">
                      {cat.binName} • {cat.disposalTag} • {cat.itemCount ?? 0} item(s)
                    </div>
                  </div>
                </div>
                <p className="muted">{cat.description}</p>
                <div className="actions">
                  <button className="btn btn-sm btn-secondary" onClick={() => startEdit(cat)}>
                    Edit
                  </button>
                  <button className="btn btn-sm btn-danger" onClick={() => onDelete(cat.id)}>
                    Delete
                  </button>
                </div>
              </article>
            ))}
          </div>
        )}
      </section>

      <aside className="panel">
        <h2>{editingId ? 'Edit Category' : 'Add Category'}</h2>
        <form className="bin-form" onSubmit={handleSubmit}>
          <label>
            Category Name
            <input
              type="text"
              placeholder="e.g. E-Waste"
              value={form.name}
              onChange={(e) => setForm({ ...form, name: e.target.value })}
              required
            />
          </label>
          <label>
            Bin Label
            <input
              type="text"
              placeholder="e.g. Red Bin"
              value={form.binName}
              onChange={(e) => setForm({ ...form, binName: e.target.value })}
              required
            />
          </label>
          <label>
            Disposal Tag
            <input
              type="text"
              placeholder="Compostable / Recyclable / Hazardous"
              value={form.disposalTag}
              onChange={(e) => setForm({ ...form, disposalTag: e.target.value })}
            />
          </label>
          <label>
            Description
            <textarea
              rows={3}
              placeholder="Short category description..."
              value={form.description}
              onChange={(e) => setForm({ ...form, description: e.target.value })}
            />
          </label>
          <label>
            Badge Color
            <input
              type="color"
              value={form.color}
              onChange={(e) => setForm({ ...form, color: e.target.value })}
            />
          </label>
          <div className="actions">
            <button className="btn btn-primary" type="submit" disabled={saving}>
              {saving ? 'Saving...' : editingId ? 'Update Category' : 'Add Category'}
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

import { useState } from 'react';

const DEFAULT_OPTIONS = 'Wet Waste, Dry Waste, Hazardous Waste';

const EMPTY_FORM = {
  itemName: '',
  question: '',
  options: DEFAULT_OPTIONS,
  correctCategory: 'Wet Waste',
  tip: '',
};

export default function QuizPanel({ quizzes, onCreate, onUpdate, onDelete }) {
  const [editingId, setEditingId] = useState(null);
  const [form, setForm] = useState(EMPTY_FORM);
  const [saving, setSaving] = useState(false);

  function startEdit(q) {
    setEditingId(q.id);
    setForm({
      itemName: q.itemName,
      question: q.question,
      options: (q.options || []).join(', '),
      correctCategory: q.correctCategory || 'Wet Waste',
      tip: q.tip || '',
    });
  }

  function resetForm() {
    setEditingId(null);
    setForm(EMPTY_FORM);
  }

  async function handleSubmit(event) {
    event.preventDefault();
    if (!form.itemName.trim() || !form.question.trim()) return;
    setSaving(true);
    try {
      const payload = {
        itemName: form.itemName.trim(),
        question: form.question.trim(),
        options: form.options
          .split(',')
          .map((o) => o.trim())
          .filter(Boolean),
        correctCategory: form.correctCategory,
        tip: form.tip.trim(),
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
        <h2>Quiz Questions ({quizzes.length})</h2>
        {quizzes.length === 0 ? (
          <p className="empty-state">No quiz questions yet.</p>
        ) : (
          <div className="card-list">
            {quizzes.map((q, index) => (
              <article className="category-card" key={q.id}>
                <div className="panel-header">
                  <strong>
                    Q{index + 1}. {q.itemName}
                  </strong>
                  <span className="badge">{q.correctCategory}</span>
                </div>
                <p style={{ margin: '4px 0 8px' }}>{q.question}</p>
                <div className="muted" style={{ marginBottom: 10 }}>
                  Options: {(q.options || []).join(' • ')}
                  {q.tip ? ` — Tip: ${q.tip}` : ''}
                </div>
                <div className="actions">
                  <button className="btn btn-sm btn-secondary" onClick={() => startEdit(q)}>
                    Edit
                  </button>
                  <button className="btn btn-sm btn-danger" onClick={() => onDelete(q.id)}>
                    Delete
                  </button>
                </div>
              </article>
            ))}
          </div>
        )}
      </section>

      <aside className="panel">
        <h2>{editingId ? 'Edit Quiz Question' : 'Add Quiz Question'}</h2>
        <form className="bin-form" onSubmit={handleSubmit}>
          <label>
            Waste Item Name
            <input
              type="text"
              placeholder="e.g. Old Newspapers"
              value={form.itemName}
              onChange={(e) => setForm({ ...form, itemName: e.target.value })}
              required
            />
          </label>
          <label>
            Question Prompt
            <textarea
              rows={2}
              placeholder="Which waste category does this item belong to?"
              value={form.question}
              onChange={(e) => setForm({ ...form, question: e.target.value })}
              required
            />
          </label>
          <label>
            Options (comma-separated)
            <input
              type="text"
              value={form.options}
              onChange={(e) => setForm({ ...form, options: e.target.value })}
            />
          </label>
          <label>
            Correct Category
            <select
              value={form.correctCategory}
              onChange={(e) => setForm({ ...form, correctCategory: e.target.value })}
            >
              <option value="Wet Waste">Wet Waste</option>
              <option value="Dry Waste">Dry Waste</option>
              <option value="Hazardous Waste">Hazardous Waste</option>
            </select>
          </label>
          <label>
            Explanation Tip
            <input
              type="text"
              placeholder="Shown after user answers..."
              value={form.tip}
              onChange={(e) => setForm({ ...form, tip: e.target.value })}
            />
          </label>
          <div className="actions">
            <button className="btn btn-primary" type="submit" disabled={saving}>
              {saving ? 'Saving...' : editingId ? 'Update Question' : 'Add Question'}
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

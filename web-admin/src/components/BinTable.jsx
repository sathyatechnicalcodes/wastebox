export default function BinTable({ bins, filter, onFilterChange, onEmpty, onDelete, onRequestPickup }) {
  const filters = ['All', 'Empty', 'Half', 'Full'];

  return (
    <section className="panel">
      <div className="panel-header">
        <h2>Waste Bins ({bins.length})</h2>
        <div className="chip-group">
          {filters.map((item) => (
            <button
              key={item}
              className={`chip ${filter === item ? 'active' : ''}`}
              onClick={() => onFilterChange(item)}
              type="button"
            >
              {item}
            </button>
          ))}
        </div>
      </div>

      {bins.length === 0 ? (
        <p className="empty-state">No bins match this filter.</p>
      ) : (
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Bin</th>
                <th>Type</th>
                <th>Fill Level</th>
                <th>Status</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {bins.map((bin) => (
                <tr key={bin.id}>
                  <td>
                    <strong>{bin.name}</strong>
                    <div className="muted">{bin.location}</div>
                  </td>
                  <td>{bin.wasteType}</td>
                  <td>
                    <div className="progress">
                      <div
                        className={`progress-bar ${bin.status.toLowerCase()}`}
                        style={{ width: `${bin.fillLevel}%` }}
                      />
                    </div>
                    <span className="muted">{bin.fillLevel}% of {bin.capacityKg} kg</span>
                  </td>
                  <td>
                    <span className={`badge ${bin.status.toLowerCase()}`}>{bin.status}</span>
                  </td>
                  <td className="actions">
                    <button className="btn btn-sm" onClick={() => onEmpty(bin.id)}>
                      Mark Empty
                    </button>
                    <button className="btn btn-sm btn-secondary" onClick={() => onRequestPickup(bin)}>
                      Pickup
                    </button>
                    <button className="btn btn-sm btn-danger" onClick={() => onDelete(bin.id)}>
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
  );
}

export default function PickupList({ pickups, onUpdateStatus }) {
  return (
    <section className="panel">
      <h2>Pickup Requests ({pickups.length})</h2>
      {pickups.length === 0 ? (
        <p className="empty-state">No pickup requests yet.</p>
      ) : (
        <ul className="pickup-list">
          {pickups.map((pickup) => (
            <li className="pickup-item" key={pickup.id}>
              <div>
                <strong>{pickup.location}</strong>
                <span className={`badge status-${pickup.status}`}>{pickup.status}</span>
                <div className="muted">
                  {pickup.wasteType} {pickup.notes ? `— ${pickup.notes}` : ''}
                </div>
              </div>
              {pickup.status !== 'completed' && (
                <button
                  className="btn btn-sm btn-primary"
                  onClick={() => onUpdateStatus(pickup.id, 'completed')}
                >
                  Complete
                </button>
              )}
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}

export default function StatCards({ stats }) {
  const cards = [
    { label: 'Total Bins', value: stats.totalBins },
    { label: 'Full Bins', value: stats.fullBins, tone: stats.fullBins > 0 ? 'danger' : 'ok' },
    { label: 'Avg Fill Level', value: `${stats.averageFillLevel}%` },
    { label: 'Pending Pickups', value: stats.pendingPickups },
    { label: 'Est. Recyclables', value: `${stats.estimatedRecyclableKg} kg` },
  ];

  return (
    <section className="stats-grid" aria-label="WasteBox summary metrics">
      {cards.map((card) => (
        <article className={`stat-card ${card.tone || ''}`} key={card.label}>
          <span className="stat-label">{card.label}</span>
          <strong className="stat-value">{card.value}</strong>
        </article>
      ))}
    </section>
  );
}

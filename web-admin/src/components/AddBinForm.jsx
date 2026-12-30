import { useState } from 'react';

const WASTE_TYPES = ['General', 'Organic', 'Plastic', 'Paper', 'E-Waste'];

export default function AddBinForm({ onAdd }) {
  const [name, setName] = useState('');
  const [location, setLocation] = useState('');
  const [wasteType, setWasteType] = useState('General');
  const [fillLevel, setFillLevel] = useState(25);
  const [capacityKg, setCapacityKg] = useState(40);
  const [submitting, setSubmitting] = useState(false);

  async function handleSubmit(event) {
    event.preventDefault();
    if (!name.trim() || !location.trim()) return;
    setSubmitting(true);
    try {
      await onAdd({
        name: name.trim(),
        location: location.trim(),
        wasteType,
        fillLevel: Number(fillLevel),
        capacityKg: Number(capacityKg),
      });
      setName('');
      setLocation('');
      setWasteType('General');
      setFillLevel(25);
      setCapacityKg(40);
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <section className="panel">
      <h2>Add Smart Bin</h2>
      <form className="bin-form" onSubmit={handleSubmit}>
        <label>
          Bin Name
          <input
            type="text"
            placeholder="e.g. Hostel Block B"
            value={name}
            onChange={(e) => setName(e.target.value)}
            required
          />
        </label>
        <label>
          Location
          <input
            type="text"
            placeholder="e.g. East Corridor"
            value={location}
            onChange={(e) => setLocation(e.target.value)}
            required
          />
        </label>
        <label>
          Waste Type
          <select value={wasteType} onChange={(e) => setWasteType(e.target.value)}>
            {WASTE_TYPES.map((type) => (
              <option key={type} value={type}>
                {type}
              </option>
            ))}
          </select>
        </label>
        <label>
          Fill Level ({fillLevel}%)
          <input
            type="range"
            min="0"
            max="100"
            value={fillLevel}
            onChange={(e) => setFillLevel(e.target.value)}
          />
        </label>
        <label>
          Capacity (kg)
          <input
            type="number"
            min="1"
            max="500"
            value={capacityKg}
            onChange={(e) => setCapacityKg(e.target.value)}
          />
        </label>
        <button className="btn btn-primary" type="submit" disabled={submitting}>
          {submitting ? 'Saving...' : 'Add Bin'}
        </button>
      </form>
    </section>
  );
}

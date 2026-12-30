import { useCallback, useEffect, useState } from 'react';
import AddBinForm from './components/AddBinForm';
import BinTable from './components/BinTable';
import Navbar from './components/Navbar';
import PickupList from './components/PickupList';
import StatCards from './components/StatCards';
import { wasteboxApi } from './services/api';

const EMPTY_STATS = {
  totalBins: 0,
  fullBins: 0,
  averageFillLevel: 0,
  pendingPickups: 0,
  estimatedRecyclableKg: 0,
};

export default function App() {
  const [bins, setBins] = useState([]);
  const [pickups, setPickups] = useState([]);
  const [stats, setStats] = useState(EMPTY_STATS);
  const [filter, setFilter] = useState('All');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const loadData = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const [binsData, pickupsData, statsData] = await Promise.all([
        wasteboxApi.getBins(),
        wasteboxApi.getPickups(),
        wasteboxApi.getStats(),
      ]);
      setBins(binsData);
      setPickups(pickupsData);
      setStats(statsData);
    } catch (err) {
      setError(`Could not reach backend API: ${err.message}. Start Node.js server in backend/.`);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  async function handleAddBin(payload) {
    await wasteboxApi.createBin(payload);
    await loadData();
  }

  async function handleEmptyBin(id) {
    await wasteboxApi.updateBin(id, { fillLevel: 0 });
    await loadData();
  }

  async function handleDeleteBin(id) {
    await wasteboxApi.deleteBin(id);
    await loadData();
  }

  async function handleRequestPickup(bin) {
    await wasteboxApi.createPickup({
      binId: bin.id,
      location: bin.location,
      wasteType: bin.wasteType,
      notes: `Requested for ${bin.name} (${bin.fillLevel}% full)`,
    });
    await loadData();
  }

  async function handleUpdatePickup(id, status) {
    await wasteboxApi.updatePickup(id, { status });
    await loadData();
  }

  const visibleBins = filter === 'All' ? bins : bins.filter((b) => b.status === filter);

  return (
    <div className="container">
      <Navbar onRefresh={loadData} loading={loading} />
      {error && <div className="alert">{error}</div>}
      <StatCards stats={stats} />
      <main className="layout-grid">
        <div className="main-column">
          <BinTable
            bins={visibleBins}
            filter={filter}
            onFilterChange={setFilter}
            onEmpty={handleEmptyBin}
            onDelete={handleDeleteBin}
            onRequestPickup={handleRequestPickup}
          />
          <PickupList pickups={pickups} onUpdateStatus={handleUpdatePickup} />
        </div>
        <aside>
          <AddBinForm onAdd={handleAddBin} />
        </aside>
      </main>
    </div>
  );
}

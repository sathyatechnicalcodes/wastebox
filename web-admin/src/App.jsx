import { useCallback, useEffect, useState } from 'react';
import AddBinForm from './components/AddBinForm';
import BinTable from './components/BinTable';
import CategoriesPanel from './components/CategoriesPanel';
import Navbar from './components/Navbar';
import PickupList from './components/PickupList';
import QuizPanel from './components/QuizPanel';
import StatCards from './components/StatCards';
import UsersPanel from './components/UsersPanel';
import WasteItemsPanel from './components/WasteItemsPanel';
import { wasteboxApi } from './services/api';

const EMPTY_STATS = {
  totalBins: 0,
  fullBins: 0,
  averageFillLevel: 0,
  pendingPickups: 0,
  estimatedRecyclableKg: 0,
};

const TABS = [
  { id: 'overview', label: 'Overview' },
  { id: 'users', label: 'Users' },
  { id: 'items', label: 'Waste Items' },
  { id: 'categories', label: 'Categories' },
  { id: 'quizzes', label: 'Quiz Questions' },
  { id: 'bins', label: 'Bins & Pickups' },
];

export default function App() {
  const [activeTab, setActiveTab] = useState('overview');
  const [database, setDatabase] = useState('json');
  const [users, setUsers] = useState([]);
  const [categories, setCategories] = useState([]);
  const [items, setItems] = useState([]);
  const [quizzes, setQuizzes] = useState([]);
  const [quizSummary, setQuizSummary] = useState({ completedQuizzes: 0, averagePercentage: 0 });
  const [bins, setBins] = useState([]);
  const [pickups, setPickups] = useState([]);
  const [stats, setStats] = useState(EMPTY_STATS);
  const [binFilter, setBinFilter] = useState('All');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const loadData = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const [
        healthData,
        usersData,
        categoriesData,
        itemsData,
        quizzesData,
        quizResultsData,
        binsData,
        pickupsData,
        statsData,
      ] = await Promise.all([
        wasteboxApi.getHealth(),
        wasteboxApi.getUsers(),
        wasteboxApi.getCategories(),
        wasteboxApi.getItems(),
        wasteboxApi.getQuizzes(),
        wasteboxApi.getQuizResults(),
        wasteboxApi.getBins(),
        wasteboxApi.getPickups(),
        wasteboxApi.getStats(),
      ]);
      setDatabase(healthData.database || 'json');
      setUsers(usersData);
      setCategories(categoriesData);
      setItems(itemsData);
      setQuizzes(quizzesData);
      setQuizSummary(quizResultsData.summary || { completedQuizzes: 0, averagePercentage: 0 });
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

  const visibleBins = binFilter === 'All' ? bins : bins.filter((b) => b.status === binFilter);

  return (
    <div className="container">
      <Navbar onRefresh={loadData} loading={loading} />

      <div className="status-strip">
        <span className="badge">Database: {database.toUpperCase()}</span>
        <span className="muted">
          Manage users, waste items, categories, quiz questions, and smart bins.
        </span>
      </div>

      {error && <div className="alert">{error}</div>}

      <nav className="tabs" aria-label="Admin dashboard sections">
        {TABS.map((tab) => (
          <button
            key={tab.id}
            type="button"
            className={`tab ${activeTab === tab.id ? 'active' : ''}`}
            onClick={() => setActiveTab(tab.id)}
          >
            {tab.label}
          </button>
        ))}
      </nav>

      {activeTab === 'overview' && (
        <>
          <section className="stats-grid" aria-label="Admin content metrics">
            <article className="stat-card">
              <span className="stat-label">Registered Users</span>
              <strong className="stat-value">{users.length}</strong>
            </article>
            <article className="stat-card">
              <span className="stat-label">Waste Items</span>
              <strong className="stat-value">{items.length}</strong>
            </article>
            <article className="stat-card">
              <span className="stat-label">Categories</span>
              <strong className="stat-value">{categories.length}</strong>
            </article>
            <article className="stat-card">
              <span className="stat-label">Quiz Questions</span>
              <strong className="stat-value">{quizzes.length}</strong>
            </article>
            <article className="stat-card">
              <span className="stat-label">Completed Quizzes</span>
              <strong className="stat-value">{quizSummary.completedQuizzes}</strong>
            </article>
          </section>
          <StatCards stats={stats} />
          <UsersPanel users={users} />
        </>
      )}

      {activeTab === 'users' && <UsersPanel users={users} />}

      {activeTab === 'items' && (
        <WasteItemsPanel
          items={items}
          categories={categories}
          onCreate={async (payload) => {
            await wasteboxApi.createItem(payload);
            await loadData();
          }}
          onUpdate={async (id, payload) => {
            await wasteboxApi.updateItem(id, payload);
            await loadData();
          }}
          onDelete={async (id) => {
            await wasteboxApi.deleteItem(id);
            await loadData();
          }}
        />
      )}

      {activeTab === 'categories' && (
        <CategoriesPanel
          categories={categories}
          onCreate={async (payload) => {
            await wasteboxApi.createCategory(payload);
            await loadData();
          }}
          onUpdate={async (id, payload) => {
            await wasteboxApi.updateCategory(id, payload);
            await loadData();
          }}
          onDelete={async (id) => {
            await wasteboxApi.deleteCategory(id);
            await loadData();
          }}
        />
      )}

      {activeTab === 'quizzes' && (
        <QuizPanel
          quizzes={quizzes}
          onCreate={async (payload) => {
            await wasteboxApi.createQuiz(payload);
            await loadData();
          }}
          onUpdate={async (id, payload) => {
            await wasteboxApi.updateQuiz(id, payload);
            await loadData();
          }}
          onDelete={async (id) => {
            await wasteboxApi.deleteQuiz(id);
            await loadData();
          }}
        />
      )}

      {activeTab === 'bins' && (
        <main className="layout-grid">
          <div className="main-column">
            <BinTable
              bins={visibleBins}
              filter={binFilter}
              onFilterChange={setBinFilter}
              onEmpty={async (id) => {
                await wasteboxApi.updateBin(id, { fillLevel: 0 });
                await loadData();
              }}
              onDelete={async (id) => {
                await wasteboxApi.deleteBin(id);
                await loadData();
              }}
              onRequestPickup={async (bin) => {
                await wasteboxApi.createPickup({
                  binId: bin.id,
                  location: bin.location,
                  wasteType: bin.wasteType,
                  notes: `Requested for ${bin.name} (${bin.fillLevel}% full)`,
                });
                await loadData();
              }}
            />
            <PickupList
              pickups={pickups}
              onUpdateStatus={async (id, status) => {
                await wasteboxApi.updatePickup(id, { status });
                await loadData();
              }}
            />
          </div>
          <aside>
            <AddBinForm
              onAdd={async (payload) => {
                await wasteboxApi.createBin(payload);
                await loadData();
              }}
            />
          </aside>
        </main>
      )}
    </div>
  );
}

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
  const [quizResults, setQuizResults] = useState([]);
  const [quizSummary, setQuizSummary] = useState({ completedQuizzes: 0, averagePercentage: 0 });
  const [bins, setBins] = useState([]);
  const [pickups, setPickups] = useState([]);
  const [stats, setStats] = useState(EMPTY_STATS);
  const [binFilter, setBinFilter] = useState('All');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');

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
      setQuizResults(quizResultsData.results || []);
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

  async function runAction(action, successMessage) {
    setError('');
    setNotice('');
    try {
      await action();
      await loadData();
      if (successMessage) setNotice(successMessage);
    } catch (err) {
      setError(err.message || 'Operation failed. Please check the backend logs.');
    }
  }

  function confirmDelete(label) {
    return window.confirm(`Delete "${label}"? This cannot be undone.`);
  }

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

      {error && <div className="alert" role="alert">{error}</div>}
      {notice && <div className="notice" role="status">{notice}</div>}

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
          onCreate={(payload) =>
            runAction(() => wasteboxApi.createItem(payload), 'Waste item added.')
          }
          onUpdate={(id, payload) =>
            runAction(() => wasteboxApi.updateItem(id, payload), 'Waste item updated.')
          }
          onDelete={(id) => {
            if (!confirmDelete('this waste item')) return;
            return runAction(() => wasteboxApi.deleteItem(id), 'Waste item deleted.');
          }}
        />
      )}

      {activeTab === 'categories' && (
        <CategoriesPanel
          categories={categories}
          onCreate={(payload) =>
            runAction(() => wasteboxApi.createCategory(payload), 'Category added.')
          }
          onUpdate={(id, payload) =>
            runAction(() => wasteboxApi.updateCategory(id, payload), 'Category updated.')
          }
          onDelete={(id) => {
            if (!confirmDelete('this category')) return;
            return runAction(() => wasteboxApi.deleteCategory(id), 'Category deleted.');
          }}
        />
      )}

      {activeTab === 'quizzes' && (
        <div className="main-column">
          <QuizPanel
            quizzes={quizzes}
            onCreate={(payload) =>
              runAction(() => wasteboxApi.createQuiz(payload), 'Quiz question added.')
            }
            onUpdate={(id, payload) =>
              runAction(() => wasteboxApi.updateQuiz(id, payload), 'Quiz question updated.')
            }
            onDelete={(id) => {
              if (!confirmDelete('this quiz question')) return;
              return runAction(() => wasteboxApi.deleteQuiz(id), 'Quiz question deleted.');
            }}
          />
          <section className="panel">
            <h2>Recent Quiz Results ({quizResults.length})</h2>
            {quizResults.length === 0 ? (
              <p className="empty-state">No quiz submissions recorded yet.</p>
            ) : (
              <div className="table-wrap">
                <table>
                  <thead>
                    <tr>
                      <th>User ID</th>
                      <th>Score</th>
                      <th>Wrong</th>
                      <th>Percentage</th>
                      <th>Completed</th>
                    </tr>
                  </thead>
                  <tbody>
                    {quizResults.map((res) => (
                      <tr key={res.id}>
                        <td className="muted">{res.userId || 'Guest'}</td>
                        <td><strong>{res.score} / {res.total}</strong></td>
                        <td>{res.wrong}</td>
                        <td><span className="badge">{res.percentage}%</span></td>
                        <td className="muted">
                          {res.completedAt ? new Date(res.completedAt).toLocaleString() : '-'}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </section>
        </div>
      )}

      {activeTab === 'bins' && (
        <main className="layout-grid">
          <div className="main-column">
            <BinTable
              bins={visibleBins}
              filter={binFilter}
              onFilterChange={setBinFilter}
              onEmpty={(id) =>
                runAction(() => wasteboxApi.updateBin(id, { fillLevel: 0 }), 'Bin marked empty.')
              }
              onDelete={(id) => {
                if (!confirmDelete('this bin')) return;
                return runAction(() => wasteboxApi.deleteBin(id), 'Bin deleted.');
              }}
              onRequestPickup={(bin) =>
                runAction(
                  () =>
                    wasteboxApi.createPickup({
                      binId: bin.id,
                      location: bin.location,
                      wasteType: bin.wasteType,
                      notes: `Requested for ${bin.name} (${bin.fillLevel}% full)`,
                    }),
                  `Pickup requested for ${bin.name}.`
                )
              }
            />
            <PickupList
              pickups={pickups}
              onUpdateStatus={(id, status) =>
                runAction(() => wasteboxApi.updatePickup(id, { status }), 'Pickup updated.')
              }
            />
          </div>
          <aside>
            <AddBinForm
              onAdd={(payload) =>
                runAction(() => wasteboxApi.createBin(payload), 'Smart bin added.')
              }
            />
          </aside>
        </main>
      )}
    </div>
  );
}

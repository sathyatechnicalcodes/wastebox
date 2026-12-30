const API_BASE = import.meta.env.VITE_API_URL || '/api';

async function request(path, options = {}) {
  const response = await fetch(`${API_BASE}${path}`, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
  });

  if (!response.ok) {
    let message = `Request failed (${response.status})`;
    try {
      const payload = await response.json();
      if (payload.error) message = payload.error;
    } catch {
      // Keep default status message
    }
    throw new Error(message);
  }

  return response.json();
}

export const wasteboxApi = {
  getHealth: () => request('/health'),
  getStats: () => request('/stats'),

  // Users
  getUsers: () => request('/auth/users'),

  // Waste Categories
  getCategories: () => request('/categories'),
  createCategory: (payload) =>
    request('/categories', { method: 'POST', body: JSON.stringify(payload) }),
  updateCategory: (id, patch) =>
    request(`/categories/${id}`, { method: 'PATCH', body: JSON.stringify(patch) }),
  deleteCategory: (id) => request(`/categories/${id}`, { method: 'DELETE' }),

  // Waste Items
  getItems: () => request('/items'),
  createItem: (payload) =>
    request('/items', { method: 'POST', body: JSON.stringify(payload) }),
  updateItem: (id, patch) =>
    request(`/items/${id}`, { method: 'PATCH', body: JSON.stringify(patch) }),
  deleteItem: (id) => request(`/items/${id}`, { method: 'DELETE' }),

  // Quiz Questions & Results
  getQuizzes: () => request('/quizzes?includeAnswers=true'),
  getQuizResults: () => request('/quizzes/results'),
  createQuiz: (payload) =>
    request('/quizzes', { method: 'POST', body: JSON.stringify(payload) }),
  updateQuiz: (id, patch) =>
    request(`/quizzes/${id}`, { method: 'PATCH', body: JSON.stringify(patch) }),
  deleteQuiz: (id) => request(`/quizzes/${id}`, { method: 'DELETE' }),

  // Smart Bins & Pickups
  getBins: () => request('/bins'),
  createBin: (bin) => request('/bins', { method: 'POST', body: JSON.stringify(bin) }),
  updateBin: (id, patch) =>
    request(`/bins/${id}`, { method: 'PATCH', body: JSON.stringify(patch) }),
  deleteBin: (id) => request(`/bins/${id}`, { method: 'DELETE' }),
  getPickups: () => request('/pickups'),
  createPickup: (pickup) =>
    request('/pickups', { method: 'POST', body: JSON.stringify(pickup) }),
  updatePickup: (id, patch) =>
    request(`/pickups/${id}`, { method: 'PATCH', body: JSON.stringify(patch) }),
};

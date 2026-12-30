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
  getStats: () => request('/stats'),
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

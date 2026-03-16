const BASE = 'http://localhost:8001';

export async function screenResume(formData) {
  const res = await fetch(BASE + '/analyze-file', { 
    method: 'POST', 
    body: formData 
  });
  if (!res.ok) { 
    const err = await res.json().catch(() => ({})); 
    throw new Error(err.detail || 'HTTP ' + res.status); 
  }
  return res.json();
}

export async function getResults() { return []; }
export async function deleteResult(id) { return {}; }
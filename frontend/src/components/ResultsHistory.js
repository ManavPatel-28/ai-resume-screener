import React, { useEffect, useState } from 'react';
import { getResults, deleteResult } from '../services/api';

function ScorePill({ score }) {
  const cls = score >= 80 ? 'score-high' : score >= 60 ? 'score-mid' : 'score-low';
  return <span className={"score-pill " + cls}>{score.toFixed(0)}%</span>;
}

export default function ResultsHistory() {
  const [results, setResults] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError]     = useState('');

  const load = async () => {
    setLoading(true);
    try { const data = await getResults(); setResults(data); }
    catch { setError('Failed to load results. Is the backend running?'); }
    finally { setLoading(false); }
  };

  useEffect(() => { load(); }, []);

  const handleDelete = async (id) => {
    if (!window.confirm('Delete this screening?')) return;
    try { await deleteResult(id); setResults(results.filter(r => r.id !== id)); }
    catch { alert('Delete failed'); }
  };

  return (
    <div>
      <div className="history-header">
        <h2>Screening History</h2>
        <button className="btn-icon" onClick={load}>Refresh</button>
      </div>
      {error && <div className="error-msg" style={{ marginBottom: 16 }}>{error}</div>}
      {loading ? <p style={{ color: 'var(--muted)' }}>Loading...</p>
      : results.length === 0 ? (
        <div className="empty-state"><div className="empty-icon">o</div><p>No screenings yet</p></div>
      ) : (
        <div className="card" style={{ padding: 0, overflow: 'hidden' }}>
          <table>
            <thead><tr>
              <th>Candidate</th><th>Job Title</th><th>Company</th>
              <th>Score</th><th>Exp</th><th>Education</th><th>Date</th><th></th>
            </tr></thead>
            <tbody>{results.map(r => (
              <tr key={r.id}>
                <td>{r.candidate_name || '-'}</td>
                <td>{r.job_title || '-'}</td>
                <td style={{ color: 'var(--muted)' }}>{r.company || '-'}</td>
                <td><ScorePill score={r.score} /></td>
                <td>{r.experience_years ?? 0}y</td>
                <td style={{ color: 'var(--muted)', fontSize: 12 }}>{r.education_level}</td>
                <td style={{ color: 'var(--muted)', fontSize: 12 }}>{new Date(r.created_at).toLocaleDateString()}</td>
                <td><button className="btn-icon" onClick={() => handleDelete(r.id)}>X</button></td>
              </tr>
            ))}</tbody>
          </table>
        </div>
      )}
    </div>
  );
}

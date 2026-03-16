# ============================================================
# Resume Screener - Complete Project Setup Script
# Run this from your project root:
# PS C:\Users\Manav\Desktop\CS336\Project> .\setup.ps1
# ============================================================

Write-Host "Creating project structure..." -ForegroundColor Cyan

# Create all folders
$folders = @(
    "frontend\src\components",
    "frontend\src\services",
    "frontend\public",
    "backend",
    "nlp",
    "db",
    "r-analytics",
    ".github\workflows"
)
foreach ($f in $folders) {
    New-Item -ItemType Directory -Force -Path $f | Out-Null
}
Write-Host "Folders created." -ForegroundColor Green

# ── Move existing files to correct locations ──────────────────
if (Test-Path "main.go")     { Move-Item -Force "main.go"     "backend\main.go" }
if (Test-Path "app.py")      { Move-Item -Force "app.py"      "nlp\app.py" }
if (Test-Path "App.js")      { Move-Item -Force "App.js"      "frontend\src\App.js" }
if (Test-Path "analytics.R") { Move-Item -Force "analytics.R" "r-analytics\analytics.R" }
Write-Host "Existing files moved." -ForegroundColor Green

# ── frontend\src\index.js ─────────────────────────────────────
@"
import React from 'react';
import ReactDOM from 'react-dom/client';
import './App.css';
import App from './App';

const root = ReactDOM.createRoot(document.getElementById('root'));
root.render(<React.StrictMode><App /></React.StrictMode>);
"@ | Set-Content "frontend\src\index.js" -Encoding UTF8
Write-Host "Created index.js" -ForegroundColor Green

# ── frontend\src\App.css ──────────────────────────────────────
@"
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

:root {
  --bg:      #0d0f14;
  --bg2:     #141720;
  --bg3:     #1c2030;
  --border:  #2a2f3e;
  --accent:  #6c63ff;
  --accent2: #a78bfa;
  --green:   #22c55e;
  --red:     #ef4444;
  --amber:   #f59e0b;
  --text:    #e8eaf0;
  --muted:   #8b92a8;
  --font:    'DM Sans', sans-serif;
  --mono:    'Space Mono', monospace;
  --radius:  12px;
}

body {
  background: var(--bg);
  color: var(--text);
  font-family: var(--font);
  font-size: 15px;
  line-height: 1.6;
  min-height: 100vh;
}

.header {
  border-bottom: 1px solid var(--border);
  background: var(--bg2);
  position: sticky;
  top: 0;
  z-index: 100;
}
.header-inner {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 24px;
  height: 60px;
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.logo { display: flex; align-items: center; gap: 10px; }
.logo-icon { font-size: 22px; color: var(--accent2); }
.logo-text {
  font-family: var(--mono);
  font-size: 16px;
  font-weight: 700;
  letter-spacing: 0.04em;
}
.nav { display: flex; gap: 4px; }
.nav-btn {
  background: none;
  border: 1px solid transparent;
  padding: 6px 16px;
  border-radius: 8px;
  color: var(--muted);
  font-family: var(--font);
  font-size: 14px;
  cursor: pointer;
  transition: all 0.15s;
}
.nav-btn:hover { color: var(--text); background: var(--bg3); }
.nav-btn.active {
  color: var(--accent2);
  border-color: var(--accent);
  background: rgba(108,99,255,0.1);
}

.main { max-width: 1200px; margin: 0 auto; padding: 40px 24px; }
.screen-layout {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 32px;
  align-items: start;
}
@media (max-width: 800px) { .screen-layout { grid-template-columns: 1fr; } }

.page-heading { margin-bottom: 28px; }
.page-heading h1 { font-size: 28px; font-weight: 600; margin-bottom: 8px; }
.page-heading p { color: var(--muted); font-size: 15px; max-width: 420px; }

.card {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 24px;
}

.form { display: flex; flex-direction: column; gap: 18px; }
.field label {
  display: block;
  font-size: 12px;
  font-weight: 500;
  letter-spacing: 0.06em;
  text-transform: uppercase;
  color: var(--muted);
  margin-bottom: 6px;
}
.field input, .field textarea {
  width: 100%;
  background: var(--bg3);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 10px 14px;
  color: var(--text);
  font-family: var(--font);
  font-size: 14px;
  outline: none;
  transition: border-color 0.15s;
  resize: vertical;
}
.field input:focus, .field textarea:focus {
  border-color: var(--accent);
  box-shadow: 0 0 0 3px rgba(108,99,255,0.12);
}
.field textarea { min-height: 120px; }
.row-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }

.drop-zone {
  border: 2px dashed var(--border);
  border-radius: 10px;
  padding: 28px;
  text-align: center;
  cursor: pointer;
  transition: all 0.2s;
  background: var(--bg3);
}
.drop-zone:hover, .drop-zone.drag-over {
  border-color: var(--accent);
  background: rgba(108,99,255,0.06);
}
.drop-zone input[type="file"] { display: none; }
.drop-icon { font-size: 28px; margin-bottom: 8px; }
.drop-label { font-size: 13px; color: var(--muted); }
.drop-label span { color: var(--accent2); font-weight: 500; cursor: pointer; }
.file-selected {
  display: flex;
  align-items: center;
  gap: 8px;
  justify-content: center;
  color: var(--green);
  font-size: 14px;
  font-weight: 500;
}

.btn-primary {
  background: var(--accent);
  color: #fff;
  border: none;
  border-radius: 8px;
  padding: 12px 24px;
  font-family: var(--font);
  font-size: 15px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.15s;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
}
.btn-primary:hover:not(:disabled) {
  background: #5b53e8;
  transform: translateY(-1px);
  box-shadow: 0 4px 16px rgba(108,99,255,0.35);
}
.btn-primary:disabled { opacity: 0.55; cursor: not-allowed; }

.spinner {
  width: 16px; height: 16px;
  border: 2px solid rgba(255,255,255,0.3);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
}
@keyframes spin { to { transform: rotate(360deg); } }

.result-card { animation: fadeUp 0.4s ease; }
@keyframes fadeUp { from { opacity:0; transform:translateY(12px); } to { opacity:1; transform:none; } }

.score-ring-wrap {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 24px 0;
}
.score-ring { position: relative; width: 120px; height: 120px; }
.score-ring svg { transform: rotate(-90deg); }
.score-ring-bg { fill: none; stroke: var(--bg3); stroke-width: 8; }
.score-ring-fg { fill: none; stroke-width: 8; stroke-linecap: round; transition: stroke-dashoffset 1s ease; }
.score-text {
  position: absolute;
  top: 50%; left: 50%;
  transform: translate(-50%, -50%);
  text-align: center;
}
.score-num { font-family: var(--mono); font-size: 26px; font-weight: 700; }
.score-label { font-size: 10px; color: var(--muted); text-transform: uppercase; letter-spacing: 0.06em; }
.verdict {
  margin-top: 10px;
  font-size: 13px;
  font-weight: 500;
  padding: 4px 14px;
  border-radius: 20px;
}

.meta-row { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin: 16px 0; }
.meta-item { background: var(--bg3); border-radius: 8px; padding: 10px 14px; }
.meta-item .mi-label { font-size: 11px; text-transform: uppercase; letter-spacing: 0.05em; color: var(--muted); margin-bottom: 2px; }
.meta-item .mi-val { font-size: 15px; font-weight: 500; }

.skills-section { margin-top: 18px; }
.skills-section h4 { font-size: 11px; text-transform: uppercase; letter-spacing: 0.07em; color: var(--muted); margin-bottom: 10px; }
.skill-tags { display: flex; flex-wrap: wrap; gap: 6px; }
.skill-tag { font-size: 12px; font-family: var(--mono); padding: 3px 10px; border-radius: 4px; }
.skill-tag.matched { background: rgba(34,197,94,0.12); color: #4ade80; border: 1px solid rgba(34,197,94,0.25); }
.skill-tag.missing { background: rgba(239,68,68,0.1); color: #f87171; border: 1px solid rgba(239,68,68,0.2); }

.summary-box {
  margin-top: 16px;
  padding: 12px 16px;
  background: var(--bg3);
  border-left: 3px solid var(--accent);
  border-radius: 0 8px 8px 0;
  font-size: 13px;
  color: var(--muted);
  line-height: 1.6;
}

.empty-state {
  background: var(--bg2);
  border: 1px dashed var(--border);
  border-radius: var(--radius);
  min-height: 320px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
  color: var(--muted);
}
.empty-icon { font-size: 36px; opacity: 0.3; }

.history-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px; }
.history-header h2 { font-size: 20px; font-weight: 600; }

table { width: 100%; border-collapse: collapse; }
thead th {
  text-align: left;
  font-size: 11px;
  text-transform: uppercase;
  letter-spacing: 0.07em;
  color: var(--muted);
  padding: 10px 14px;
  border-bottom: 1px solid var(--border);
}
tbody tr { border-bottom: 1px solid var(--border); transition: background 0.1s; }
tbody tr:hover { background: var(--bg3); }
tbody td { padding: 12px 14px; font-size: 14px; }

.score-pill { display: inline-block; font-family: var(--mono); font-size: 13px; font-weight: 700; padding: 2px 10px; border-radius: 4px; }
.score-high { background: rgba(34,197,94,0.15); color: #4ade80; }
.score-mid  { background: rgba(245,158,11,0.15); color: #fbbf24; }
.score-low  { background: rgba(239,68,68,0.12); color: #f87171; }

.btn-icon {
  background: none;
  border: 1px solid var(--border);
  border-radius: 6px;
  color: var(--muted);
  cursor: pointer;
  padding: 4px 10px;
  font-size: 12px;
  transition: all 0.15s;
}
.btn-icon:hover { color: var(--red); border-color: var(--red); }

.error-msg {
  background: rgba(239,68,68,0.1);
  border: 1px solid rgba(239,68,68,0.3);
  color: #f87171;
  border-radius: 8px;
  padding: 10px 14px;
  font-size: 13px;
}
"@ | Set-Content "frontend\src\App.css" -Encoding UTF8
Write-Host "Created App.css" -ForegroundColor Green

# ── frontend\src\components\ScreenForm.js ─────────────────────
@"
import React, { useState, useRef } from 'react';
import { screenResume } from '../services/api';

export default function ScreenForm({ onResult }) {
  const [file, setFile]         = useState(null);
  const [dragOver, setDragOver] = useState(false);
  const [loading, setLoading]   = useState(false);
  const [error, setError]       = useState('');
  const fileRef = useRef();

  const [form, setForm] = useState({
    candidate_name: '', job_title: '', company: '', job_description: '',
  });

  const handleChange = (e) => setForm({ ...form, [e.target.name]: e.target.value });

  const handleDrop = (e) => {
    e.preventDefault(); setDragOver(false);
    const dropped = e.dataTransfer.files[0];
    if (dropped?.type === 'application/pdf') setFile(dropped);
    else setError('Only PDF files are supported.');
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!file) return setError('Please upload a resume PDF.');
    if (!form.job_description.trim()) return setError('Please enter a job description.');
    setError(''); setLoading(true);
    try {
      const data = new FormData();
      data.append('resume', file);
      data.append('candidate_name', form.candidate_name);
      data.append('job_title', form.job_title);
      data.append('company', form.company);
      data.append('job_description', form.job_description);
      const result = await screenResume(data);
      onResult(result);
    } catch (err) {
      setError(err.message || 'Screening failed. Is the backend running?');
    } finally { setLoading(false); }
  };

  return (
    <div className="card">
      <form className="form" onSubmit={handleSubmit}>
        <div
          className={"drop-zone" + (dragOver ? " drag-over" : "")}
          onDragOver={(e) => { e.preventDefault(); setDragOver(true); }}
          onDragLeave={() => setDragOver(false)}
          onDrop={handleDrop}
          onClick={() => fileRef.current.click()}
        >
          <input ref={fileRef} type="file" accept=".pdf" onChange={(e) => setFile(e.target.files[0])} />
          {file ? (
            <div className="file-selected"><span>checkmark</span><span>{file.name}</span></div>
          ) : (
            <><div className="drop-icon">up arrow</div><div className="drop-label">Drag and drop PDF or <span>browse</span></div></>
          )}
        </div>
        <div className="row-2">
          <div className="field">
            <label>Candidate name</label>
            <input name="candidate_name" value={form.candidate_name} onChange={handleChange} placeholder="Jane Doe" />
          </div>
          <div className="field">
            <label>Job title</label>
            <input name="job_title" value={form.job_title} onChange={handleChange} placeholder="ML Engineer" />
          </div>
        </div>
        <div className="field">
          <label>Company (optional)</label>
          <input name="company" value={form.company} onChange={handleChange} placeholder="Acme Corp" />
        </div>
        <div className="field">
          <label>Job description *</label>
          <textarea name="job_description" value={form.job_description} onChange={handleChange} placeholder="Paste the full job description here..." rows={6} />
        </div>
        {error && <div className="error-msg">{error}</div>}
        <button type="submit" className="btn-primary" disabled={loading}>
          {loading ? <><div className="spinner" /> Analyzing...</> : 'Screen Resume'}
        </button>
      </form>
    </div>
  );
}
"@ | Set-Content "frontend\src\components\ScreenForm.js" -Encoding UTF8
Write-Host "Created ScreenForm.js" -ForegroundColor Green

# ── frontend\src\components\ResultCard.js ────────────────────
@"
import React from 'react';

function getScoreColor(score) {
  if (score >= 80) return '#22c55e';
  if (score >= 60) return '#f59e0b';
  return '#ef4444';
}

function getVerdict(score) {
  if (score >= 80) return { label: 'Strong Match',   bg: 'rgba(34,197,94,0.12)',  color: '#4ade80' };
  if (score >= 60) return { label: 'Good Match',     bg: 'rgba(245,158,11,0.12)', color: '#fbbf24' };
  if (score >= 40) return { label: 'Moderate Match', bg: 'rgba(245,158,11,0.08)', color: '#fbbf24' };
  return             { label: 'Weak Match',      bg: 'rgba(239,68,68,0.1)',   color: '#f87171' };
}

export default function ResultCard({ result }) {
  const score   = result.score ?? 0;
  const color   = getScoreColor(score);
  const verdict = getVerdict(score);
  const circumference = 2 * Math.PI * 50;
  const dash = (score / 100) * circumference;

  return (
    <div className="card result-card">
      <div className="score-ring-wrap">
        <div className="score-ring">
          <svg width="120" height="120" viewBox="0 0 120 120">
            <circle className="score-ring-bg" cx="60" cy="60" r="50" />
            <circle className="score-ring-fg" cx="60" cy="60" r="50"
              stroke={color}
              strokeDasharray={dash + " " + circumference}
              strokeDashoffset="0" />
          </svg>
          <div className="score-text">
            <div className="score-num" style={{ color }}>{score.toFixed(0)}%</div>
            <div className="score-label">Match</div>
          </div>
        </div>
        <div className="verdict" style={{ background: verdict.bg, color: verdict.color }}>{verdict.label}</div>
      </div>
      <div className="meta-row">
        <div className="meta-item"><div className="mi-label">Experience</div><div className="mi-val">{result.experience_years || 0} yrs</div></div>
        <div className="meta-item"><div className="mi-label">Education</div><div className="mi-val">{result.education_level || '-'}</div></div>
        <div className="meta-item"><div className="mi-label">Skills matched</div><div className="mi-val" style={{ color: '#4ade80' }}>{result.matched_skills?.length ?? 0}</div></div>
        <div className="meta-item"><div className="mi-label">Skills missing</div><div className="mi-val" style={{ color: '#f87171' }}>{result.missing_skills?.length ?? 0}</div></div>
      </div>
      {result.matched_skills?.length > 0 && (
        <div className="skills-section">
          <h4>Matched skills</h4>
          <div className="skill-tags">{result.matched_skills.map(s => <span key={s} className="skill-tag matched">{s}</span>)}</div>
        </div>
      )}
      {result.missing_skills?.length > 0 && (
        <div className="skills-section" style={{ marginTop: 14 }}>
          <h4>Missing skills</h4>
          <div className="skill-tags">{result.missing_skills.map(s => <span key={s} className="skill-tag missing">{s}</span>)}</div>
        </div>
      )}
      {result.summary && <div className="summary-box">{result.summary}</div>}
    </div>
  );
}
"@ | Set-Content "frontend\src\components\ResultCard.js" -Encoding UTF8
Write-Host "Created ResultCard.js" -ForegroundColor Green

# ── frontend\src\components\ResultsHistory.js ────────────────
@"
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
"@ | Set-Content "frontend\src\components\ResultsHistory.js" -Encoding UTF8
Write-Host "Created ResultsHistory.js" -ForegroundColor Green

# ── frontend\src\services\api.js ─────────────────────────────
@"
const BASE = 'http://localhost:8080/api';

export async function screenResume(formData) {
  const res = await fetch(BASE + '/screen', { method: 'POST', body: formData });
  if (!res.ok) { const err = await res.json().catch(() => ({})); throw new Error(err.error || 'HTTP ' + res.status); }
  return res.json();
}

export async function getResults() {
  const res = await fetch(BASE + '/results');
  if (!res.ok) throw new Error('HTTP ' + res.status);
  return res.json();
}

export async function deleteResult(id) {
  const res = await fetch(BASE + '/results/' + id, { method: 'DELETE' });
  if (!res.ok) throw new Error('HTTP ' + res.status);
  return res.json();
}
"@ | Set-Content "frontend\src\services\api.js" -Encoding UTF8
Write-Host "Created api.js" -ForegroundColor Green

# ── frontend\public\index.html ───────────────────────────────
@"
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Resume Screener AI</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600&family=Space+Mono:wght@400;700&display=swap" rel="stylesheet">
  </head>
  <body>
    <div id="root"></div>
  </body>
</html>
"@ | Set-Content "frontend\public\index.html" -Encoding UTF8
Write-Host "Created index.html" -ForegroundColor Green

# ── frontend\package.json ─────────────────────────────────────
@"
{
  "name": "resume-screener-frontend",
  "version": "1.0.0",
  "private": true,
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-scripts": "5.0.1",
    "axios": "^1.6.0"
  },
  "scripts": {
    "start": "react-scripts start",
    "build": "react-scripts build",
    "test": "react-scripts test"
  },
  "browserslist": {
    "production": [">0.2%", "not dead"],
    "development": ["last 1 chrome version"]
  }
}
"@ | Set-Content "frontend\package.json" -Encoding UTF8
Write-Host "Created package.json" -ForegroundColor Green

# ── db\schema.sql ─────────────────────────────────────────────
@"
CREATE DATABASE resume_screener;
\c resume_screener;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE job_descriptions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    company TEXT,
    description TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE resumes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    candidate_name TEXT,
    file_name TEXT NOT NULL,
    raw_text TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE screenings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    resume_id UUID REFERENCES resumes(id) ON DELETE CASCADE,
    job_id UUID REFERENCES job_descriptions(id) ON DELETE CASCADE,
    score NUMERIC(5,2) NOT NULL,
    matched_skills TEXT[],
    missing_skills TEXT[],
    experience_years INT,
    education_level TEXT,
    summary TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_screenings_score ON screenings(score DESC);
CREATE INDEX idx_screenings_job ON screenings(job_id);

CREATE VIEW screening_analytics AS
SELECT s.id, s.score, s.matched_skills, s.missing_skills,
       s.experience_years, s.education_level,
       r.candidate_name, j.title AS job_title, j.company, s.created_at
FROM screenings s
JOIN resumes r ON r.id = s.resume_id
JOIN job_descriptions j ON j.id = s.job_id;
"@ | Set-Content "db\schema.sql" -Encoding UTF8
Write-Host "Created schema.sql" -ForegroundColor Green

# ── nlp\requirements.txt ─────────────────────────────────────
@"
fastapi==0.104.1
uvicorn==0.24.0
spacy==3.7.2
sentence-transformers==2.2.2
pdfplumber==0.10.3
python-multipart==0.0.6
numpy==1.26.2
scikit-learn==1.3.2
"@ | Set-Content "nlp\requirements.txt" -Encoding UTF8
Write-Host "Created requirements.txt" -ForegroundColor Green

# ── backend\.env.example ──────────────────────────────────────
@"
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=yourpassword
DB_NAME=resume_screener
NLP_SERVICE_URL=http://localhost:8001
PORT=8080
"@ | Set-Content "backend\.env.example" -Encoding UTF8

# Copy .env.example to .env
Copy-Item "backend\.env.example" "backend\.env"
Write-Host "Created .env files" -ForegroundColor Green

# ── backend\go.mod ────────────────────────────────────────────
@"
module resume-screener

go 1.21

require (
	github.com/gin-contrib/cors v1.4.0
	github.com/gin-gonic/gin v1.9.1
	github.com/google/uuid v1.4.0
	github.com/jackc/pgx/v5 v5.5.0
	github.com/joho/godotenv v1.5.1
)
"@ | Set-Content "backend\go.mod" -Encoding UTF8
Write-Host "Created go.mod" -ForegroundColor Green

# ── .gitignore ────────────────────────────────────────────────
@"
node_modules/
build/
.env
__pycache__/
*.pyc
.venv/
venv/
uploads/
"@ | Set-Content ".gitignore" -Encoding UTF8
Write-Host "Created .gitignore" -ForegroundColor Green

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " All files created successfully!" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. cd nlp  ->  pip install -r requirements.txt" -ForegroundColor White
Write-Host "2. python -m spacy download en_core_web_md" -ForegroundColor White
Write-Host "3. python app.py" -ForegroundColor White
Write-Host ""
Write-Host "4. cd ../backend  ->  go mod tidy  ->  go run main.go" -ForegroundColor White
Write-Host ""
Write-Host "5. cd ../frontend  ->  npm install  ->  npm start" -ForegroundColor White

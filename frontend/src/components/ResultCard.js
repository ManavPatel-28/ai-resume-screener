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

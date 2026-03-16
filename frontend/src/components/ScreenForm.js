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
            <div className="file-selected"><span></span><span>{file.name}</span></div>
          ) : (
            <><div className="drop-icon">📄</div><div className="drop-label">Drag and drop PDF or <span>browse</span></div></>
          )}
        </div>
        <div className="row-2">
          <div className="field">
            <label>Candidate name</label>
            <input name="candidate_name" value={form.candidate_name} onChange={handleChange} placeholder="" />
          </div>
          <div className="field">
            <label>Job title</label>
            <input name="job_title" value={form.job_title} onChange={handleChange} placeholder="" />
          </div>
        </div>
        <div className="field">
          <label>Company (optional)</label>
          <input name="company" value={form.company} onChange={handleChange} placeholder="" />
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



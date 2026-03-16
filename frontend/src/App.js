import React, { useState } from 'react';
import ScreenForm from './components/ScreenForm';
import ResultCard from './components/ResultCard';
import './App.css';

function App() {
  const [latestResult, setLatestResult] = useState(null);

  return (
    <div className="app">
      <header className="header">
        <div className="header-inner">
          <div className="logo">
            <span className="logo-icon">◈</span>
            <span className="logo-text">ResumeAI</span>
          </div>
        </div>
      </header>

      <main className="main">
        <div className="screen-layout">
          <div className="screen-left">
            <div className="page-heading">
              <h1>AI Resume Screener</h1>
              <p>Upload a resume PDF and paste a job description to get an instant match score powered by NLP.</p>
            </div>
            <ScreenForm
              onResult={(result) => {
                setLatestResult(result);
              }}
            />
          </div>
          <div className="screen-right">
            {latestResult ? (
              <ResultCard result={latestResult} />
            ) : (
              <div className="empty-state">
                <div className="empty-icon">◎</div>
                <p>Your screening result will appear here</p>
              </div>
            )}
          </div>
        </div>
      </main>
    </div>
  );
}

export default App;
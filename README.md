# Resume Screener AI

An end-to-end AI-powered resume screening tool using React, Go, Python (NLP), R, PostgreSQL, Power BI, and CI/CD.

## Tech Stack
| Layer | Technology |
|-------|-----------|
| Frontend | React + JS |
| Backend API | Go (Gin framework) |
| AI / NLP | Python, spaCy, HuggingFace |
| Analytics | R |
| Database | PostgreSQL |
| Visualization | Power BI |
| CI/CD | GitHub Actions |
| OS | Unix/Linux (runs on Windows via Docker) |

## Prerequisites (Windows)
- [Node.js 18+](https://nodejs.org)
- [Go 1.21+](https://go.dev/dl/)
- [Python 3.10+](https://python.org)
- [R 4.3+](https://cran.r-project.org)
- [PostgreSQL 15+](https://www.postgresql.org/download/windows/)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (optional, for Linux env)

## Quick Start

### 1. Clone & setup
```bash
git clone https://github.com/YOUR_USERNAME/resume-screener
cd resume-screener
```

### 2. Database setup
```bash
psql -U postgres -f db/schema.sql
```

### 3. Python NLP service
```bash
cd nlp
pip install -r requirements.txt
python -m spacy download en_core_web_md
python app.py
# Runs on http://localhost:8001
```

### 4. Go backend
```bash
cd backend
go mod tidy
go run main.go
# Runs on http://localhost:8080
```

### 5. React frontend
```bash
cd frontend
npm install
npm start
# Runs on http://localhost:3000
```

### 6. R analytics (optional)
```bash
cd r-analytics
Rscript analytics.R
```

## Project Structure
```
resume-screener/
├── frontend/          # React app
├── backend/           # Go REST API
├── nlp/               # Python NLP microservice
├── r-analytics/       # R statistical analysis
├── db/                # PostgreSQL schema & migrations
└── .github/workflows/ # CI/CD pipelines
```

## API Endpoints
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | /api/screen | Upload resume + job description |
| GET | /api/results/:id | Get screening result |
| GET | /api/results | Get all results |
| DELETE | /api/results/:id | Delete a result |

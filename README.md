# 🤖 AI Resume Screener

A full-stack AI-powered resume screening application that analyzes resumes against job descriptions using NLP and semantic similarity scoring.

![Demo](https://img.shields.io/badge/status-active-brightgreen) ![Python](https://img.shields.io/badge/Python-3.12-blue) ![Go](https://img.shields.io/badge/Go-1.26-00ADD8) ![React](https://img.shields.io/badge/React-18-61DAFB) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-336791)



## 🧠 How It Works

1. User uploads a **PDF resume** and pastes a **job description**
2. The **React frontend** sends the data to the **Go REST API**
3. The Go API forwards it to the **Python NLP service**
4. The NLP service:
   - Extracts text from the PDF using `pdfplumber`
   - Detects skills using regex pattern matching against a curated skills database
   - Calculates semantic similarity using **HuggingFace sentence-transformers** (`all-MiniLM-L6-v2`)
   - Extracts experience years from date ranges (handles formats like `Sept 2025 – Present`)
   - Detects education level (PhD, Master's, Bachelor's pursuing, etc.)
5. Results are stored in **PostgreSQL** and returned to the frontend
6. **R analytics** scripts analyze score distributions and skill gaps

---

## 🏗️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | React 18, JavaScript, CSS |
| Backend API | Go 1.26, Gin framework |
| AI / NLP | Python 3.12, spaCy, HuggingFace Transformers |
| Database | PostgreSQL 17 |
| Analytics | R |
| Visualization | Power BI |
| CI/CD | GitHub Actions |
| Containerization | Docker, Docker Compose |

---

## 📁 Project Structure

```
ai-resume-screener/
├── frontend/               # React UI
│   └── src/
│       ├── components/
│       │   ├── ScreenForm.js
│       │   └── ResultCard.js
│       └── services/
│           └── api.js
├── backend/                # Go REST API
│   ├── main.go
│   └── .env.example
├── nlp/                    # Python NLP service
│   ├── app.py
│   └── requirements.txt
├── db/                     # PostgreSQL schema
│   └── schema.sql
├── r-analytics/            # R analytics scripts
│   └── analytics.R
├── .github/workflows/      # CI/CD pipeline
│   └── ci.yml
└── docker-compose.yml
```

---

## 🚀 Getting Started

### Prerequisites

- [Node.js](https://nodejs.org/) (v18+)
- [Go](https://go.dev/dl/) (v1.21+)
- [Python](https://www.python.org/) (v3.10+)
- [PostgreSQL](https://www.postgresql.org/) (v17)

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/ai-resume-screener.git
cd ai-resume-screener
```

### 2. Set up the database

```bash
psql -U postgres -c "CREATE DATABASE resume_screener;"
psql -U postgres -d resume_screener -f db/schema.sql
```

### 3. Configure environment variables

```bash
cp backend/.env.example backend/.env
# Edit backend/.env with your PostgreSQL password
```

### 4. Install dependencies and run all services

**Terminal 1 — Python NLP service:**
```bash
cd nlp
pip install -r requirements.txt
python -m spacy download en_core_web_md
python app.py
# Running on http://localhost:8001
```

**Terminal 2 — Go backend:**
```bash
cd backend
go mod tidy
go run main.go
# Running on http://localhost:8080
```

**Terminal 3 — React frontend:**
```bash
cd frontend
npm install
npm start
# Running on http://localhost:3000
```

---

## 🔌 API Endpoints

### Python NLP Service (`localhost:8001`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/analyze-file` | Analyze PDF resume + job description |
| POST | `/analyze` | Analyze raw text resume + job description |
| GET | `/health` | Health check |

### Go REST API (`localhost:8080`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/screen` | Screen a resume |
| GET | `/api/results` | Get all screening results |
| GET | `/api/results/:id` | Get a single result |
| DELETE | `/api/results/:id` | Delete a result |
| GET | `/api/health` | Health check |

---

## 🧪 NLP Features

- **Semantic similarity** — cosine similarity between resume and job description embeddings using `all-MiniLM-L6-v2`
- **Skill extraction** — regex-based matching against 60+ technical and soft skills
- **Experience detection** — parses date ranges including formats like `Sept 2025 – Present`, `Jan 2022 - Dec 2023`
- **Education detection** — identifies PhD, Master's, Bachelor's (pursuing), Associate's, etc.
- **Smart scoring** — base similarity score + skill match bonus (capped at 100)

---

## 🗄️ Database Schema

```sql
-- Core tables
job_descriptions  -- stores job description text and metadata
resumes           -- stores candidate info and extracted resume text  
screenings        -- stores match scores, skills, experience, education

-- Analytics view
screening_analytics  -- aggregated view for R/Power BI reporting
```

---

## 📊 Analytics

The `r-analytics/analytics.R` script connects to PostgreSQL and generates:
- Score distribution histograms
- Skill gap frequency analysis
- Candidate ranking reports
- Exports `analytics_summary.json` for Power BI dashboards

---

## 🐳 Docker (Optional)

```bash
docker-compose up --build
```

All three services (frontend, backend, nlp) will start automatically.

---

## 🔄 CI/CD

GitHub Actions pipeline (`.github/workflows/ci.yml`) runs on every push:
- Lints and tests the Go backend
- Runs Python NLP service tests
- Builds the React frontend

---

## 📝 Environment Variables

Create `backend/.env` based on `backend/.env.example`:

```env
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=your_password
DB_NAME=resume_screener
NLP_SERVICE_URL=http://localhost:8001
PORT=8080
```

---

## 👤 Author

**Manav Sachin Patel**
- [GitHub](https://github.com/ManavPatel-28)
- [LinkedIn](https://www.linkedin.com/in/manav-patel-211467333)

---



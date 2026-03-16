"""
Resume Screener NLP Service - Improved Accuracy
Run: python app.py
"""

import re
import io
import logging
import datetime
from fastapi import FastAPI, UploadFile, File, Form, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import pdfplumber
import spacy
import numpy as np
from sentence_transformers import SentenceTransformer
from sklearn.metrics.pairwise import cosine_similarity

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(title="Resume Screener NLP Service")
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])

logger.info("Loading spaCy model...")
nlp = spacy.load("en_core_web_md")
logger.info("Loading sentence-transformers model...")
embedder = SentenceTransformer("all-MiniLM-L6-v2")

TECH_SKILLS = [
    "python","javascript","typescript","java","go","golang","r","c++","c#",
    "swift","kotlin","rust","php","ruby","scala","matlab",
    "react","angular","vue","node.js","django","flask","fastapi","spring",
    "html","css","tailwind","bootstrap","graphql","rest api",
    "machine learning","deep learning","nlp","computer vision","tensorflow",
    "pytorch","keras","scikit-learn","pandas","numpy","huggingface",
    "transformers","bert","gpt","llm","rag","langchain",
    "sql","postgresql","mysql","mongodb","redis","elasticsearch",
    "spark","hadoop","kafka","airflow","dbt","snowflake","bigquery",
    "aws","azure","gcp","docker","kubernetes","terraform","ansible",
    "ci/cd","github actions","jenkins","linux","bash","git",
    "power bi","tableau","excel","looker","data visualization",
    "agile","scrum","leadership","communication","problem solving",
]

EDUCATION_PATTERNS = [
    (r'\bph\.?d\b', "PhD"),
    (r'\bdoctor(?:ate|al)\b', "PhD"),
    (r'\bm\.?s\.?\b|\bm\.?sc\.?\b', "Master's"),
    (r'\bmaster(?:\'?s)?\s+(?:of|in|degree)\b', "Master's"),
    (r'\bmba\b', "Master's"),
    (r'\bpursuing\b.{0,50}\b(?:bachelor|b\.tech|b\.sc|bs|be)\b', "Bachelor's (pursuing)"),
    (r'\b(?:bachelor|b\.tech|b\.sc|bs|be)\b.{0,50}\bpursuing\b', "Bachelor's (pursuing)"),
    (r'\bcurrently\b.{0,80}\b(?:bachelor|b\.tech|b\.sc|degree)\b', "Bachelor's (pursuing)"),
    (r'\bexpected\b.{0,30}\b20\d{2}\b', "Bachelor's (pursuing)"),
    (r'\bexpected\s+graduation\b', "Bachelor's (pursuing)"),
    (r'\bgraduating\s+in\b', "Bachelor's (pursuing)"),
    (r'\bb\.?s\.?\b|\bb\.?sc\.?\b', "Bachelor's"),
    (r'\bb\.?tech\b|\bb\.?e\.?\b', "Bachelor's"),
    (r'\bbachelor(?:\'?s)?\s+(?:of|in|degree)\b', "Bachelor's"),
    (r'\bundergraduate\b', "Bachelor's"),
    (r'\bassociate(?:\'?s)?\s+(?:of|in|degree)\b', "Associate's"),
    (r'\bdiploma\b', "Diploma"),
    (r'\bbootcamp\b', "Bootcamp"),
    (r'\bcertifi(?:ed|cation)\b', "Certification"),
]

MONTH_MAP = {
    'jan':1,'feb':2,'mar':3,'apr':4,'may':5,'jun':6,
    'jul':7,'aug':8,'sep':9,'oct':10,'nov':11,'dec':12
}

def extract_text_from_pdf(file_bytes):
    text = ""
    with pdfplumber.open(io.BytesIO(file_bytes)) as pdf:
        for page in pdf.pages:
            t = page.extract_text()
            if t: text += t + "\n"
    return text.strip()

def extract_skills(text):
    text_lower = text.lower()
    return [s for s in TECH_SKILLS if re.search(r'\b' + re.escape(s) + r'\b', text_lower)]

def extract_experience_years(text):
    text_lower = text.lower()
    current_year = datetime.datetime.now().year
    current_month = datetime.datetime.now().month

    # Direct mention of years
    for pattern in [
        r'(\d+)\+?\s*years?\s+of\s+(?:work\s+)?experience',
        r'(\d+)\+?\s*years?\s+(?:work\s+)?experience',
    ]:
        m = re.search(pattern, text_lower)
        if m and int(m.group(1)) <= 30:
            return int(m.group(1))

    # Find experience section - handles plain "EXPERIENCE" heading too
    work_match = re.search(
        r'experience\s*\n(.*?)(?:\n\s*(?:education|skills|projects|certifications|awards|activities|leadership)\s*\n|\Z)',
        text_lower, re.DOTALL | re.IGNORECASE
    )
    section_text = work_match.group(1) if work_match else text_lower

    total_months = 0

    # Pattern 1: "Sept 2025 - Present" or "Jan 2022 - Dec 2023"
    month_year_pattern = r'(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)\w*\s+(20\d{2})\s*[-\u2013\u2014\s]+\s*(?:(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)\w*\s+)?(20\d{2}|present|current)'
    for m in re.finditer(month_year_pattern, section_text):
        start_month = MONTH_MAP.get(m.group(1)[:3], 1)
        start_year  = int(m.group(2))
        end_str     = m.group(4).lower()
        if end_str in ('present', 'current'):
            end_year, end_month = current_year, current_month
        else:
            end_year  = int(end_str)
            end_month = MONTH_MAP.get((m.group(3) or 'dec')[:3], 12)
        months = max(0, (end_year - start_year) * 12 + (end_month - start_month))
        total_months += months

    # Pattern 2: plain "2022 - 2024"
    if total_months == 0:
        for m in re.finditer(r'(20\d{2})\s*[-–]+\s*(20\d{2}|present|current)', section_text):
            start_year = int(m.group(1))
            end_str    = m.group(2).lower()
            end_year   = current_year if end_str in ('present','current') else int(end_str)
            total_months += max(0, (end_year - start_year) * 12)

    if total_months > 0:
        years = round(total_months / 12, 1)
        return years

    # Student with no listed dates
    student_indicators = [
        r'currently\s+(?:pursuing|enrolled|studying)',
        r'expected\s+graduation', r'graduating\s+in',
        r'gpa\s*[:\-]?\s*\d', r'relevant\s+coursework',
    ]
    if any(re.search(p, text_lower) for p in student_indicators):
        return 0

    return 0

def extract_education(text):
    text_lower = text.lower()
    for pattern, label in EDUCATION_PATTERNS:
        if re.search(pattern, text_lower):
            return label
    return "Not specified"

def compute_similarity(resume_text, job_description):
    emb = embedder.encode([resume_text[:1000], job_description[:1000]])
    return round(float(cosine_similarity([emb[0]], [emb[1]])[0][0]) * 100, 2)

def generate_summary(score, matched, missing, experience, education):
    verdict = "Strong match" if score>=80 else "Good match" if score>=60 else "Moderate match" if score>=40 else "Weak match"
    exp_text = f"{experience} years of experience" if experience > 0 else "entry-level / student"
    summary = f"{verdict} ({score:.0f}% similarity). Candidate is {exp_text}, {education} education. Matches {len(matched)} required skills. "
    if missing: summary += f"Missing: {', '.join(missing[:5])}."
    return summary

def run_analysis(resume_text, job_description):
    resume_skills = extract_skills(resume_text)
    jd_skills     = extract_skills(job_description)
    matched = [s for s in jd_skills if s in resume_skills]
    missing = [s for s in jd_skills if s not in resume_skills]
    extra   = [s for s in resume_skills if s not in jd_skills]
    score   = compute_similarity(resume_text, job_description)
    exp     = extract_experience_years(resume_text)
    edu     = extract_education(resume_text)
    final   = min(round(score + min(len(matched)*1.5, 15), 2), 100.0)
    return {
        "score": final, "matched_skills": matched, "missing_skills": missing,
        "extra_skills": extra, "experience_years": exp,
        "education_level": edu, "summary": generate_summary(final, matched, missing, exp, edu),
    }

class TextAnalysisRequest(BaseModel):
    resume_text: str
    job_description: str

@app.post("/analyze")
async def analyze_text(req: TextAnalysisRequest):
    return run_analysis(req.resume_text, req.job_description)

@app.post("/analyze-file")
async def analyze_file(resume: UploadFile = File(...), job_description: str = Form(...)):
    if not resume.filename.lower().endswith(".pdf"):
        raise HTTPException(status_code=400, detail="Only PDF files supported")
    file_bytes = await resume.read()
    try:
        resume_text = extract_text_from_pdf(file_bytes)
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"PDF parsing error: {e}")
    if not resume_text.strip():
        raise HTTPException(status_code=400, detail="Could not extract text from PDF")
    return run_analysis(resume_text, job_description)

@app.get("/health")
async def health():
    return {"status": "ok", "service": "resume-screener-nlp"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("app:app", host="0.0.0.0", port=8001, reload=True)
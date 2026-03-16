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


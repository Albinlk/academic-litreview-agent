CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS papers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  abstract TEXT,
  year INT,
  venue TEXT,
  doi TEXT,
  pdf_url TEXT,
  source TEXT,
  topic TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS papers_doi_unique_idx
  ON papers (doi)
  WHERE doi IS NOT NULL AND doi <> '';

CREATE TABLE IF NOT EXISTS paper_scores (
  paper_id UUID PRIMARY KEY REFERENCES papers(id) ON DELETE CASCADE,
  relevance FLOAT,
  novelty FLOAT,
  venue_score FLOAT,
  notes TEXT
);

CREATE TABLE IF NOT EXISTS summaries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  paper_id UUID UNIQUE REFERENCES papers(id) ON DELETE CASCADE,
  summary TEXT,
  problem TEXT,
  method TEXT,
  result TEXT,
  limitation TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS research_runs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  topic TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'queued',
  stage TEXT NOT NULL DEFAULT 'queued',
  progress INT NOT NULL DEFAULT 0,
  message TEXT,
  paper_ids UUID[] DEFAULT '{}',
  error TEXT,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

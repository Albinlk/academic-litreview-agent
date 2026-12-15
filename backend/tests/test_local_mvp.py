import unittest
from uuid import uuid4

from fastapi.testclient import TestClient

from backend.main import app
from backend.models.results import ResultsPaper, ResultsResponse
from backend.services.score import _stub_score
from backend.services.search import _normalize_semantic_scholar, _stub_papers
from backend.services.summarize import _stub_summary


class LocalMvpTests(unittest.TestCase):
    def test_health_endpoint(self):
        client = TestClient(app)

        response = client.get("/health")

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json(), {"status": "ok"})
        self.assertEqual(app.title, "AcademicResearchAgent API")

    def test_semantic_scholar_normalization(self):
        paper = _normalize_semantic_scholar(
            {
                "title": "A useful paper",
                "abstract": "Abstract text",
                "year": 2025,
                "venue": "ACM Computing Surveys",
                "externalIds": {"DOI": "10.1000/example"},
                "openAccessPdf": {"url": "https://example.com/paper.pdf"},
                "url": "https://example.com/page",
            },
            "agentic review",
        )

        self.assertEqual(paper["title"], "A useful paper")
        self.assertEqual(paper["doi"], "10.1000/example")
        self.assertEqual(paper["pdf_url"], "https://example.com/paper.pdf")
        self.assertEqual(paper["source"], "semantic_scholar")
        self.assertEqual(paper["topic"], "agentic review")

    def test_search_stub_is_deterministic_and_bounded(self):
        first = _stub_papers("agentic ai", 50)
        second = _stub_papers("agentic ai", 50)

        self.assertEqual(first, second)
        self.assertEqual(len(first), 5)
        self.assertTrue(all(paper["source"] == "stub" for paper in first))
        self.assertTrue(all(paper["doi"] for paper in first))

    def test_score_fallback_uses_topic_overlap_and_venue(self):
        score = _stub_score(
            {
                "title": "Agentic AI systems",
                "abstract": "Cybersecurity agents and evaluation",
                "year": 2024,
                "venue": "IEEE Access",
            },
            "agentic AI cybersecurity",
        )

        self.assertGreaterEqual(score["relevance"], 7.0)
        self.assertEqual(score["novelty"], 6.8)
        self.assertEqual(score["venue_score"], 2.0)
        self.assertIn("fallback", score["notes"].lower())

    def test_summary_fallback_has_structured_fields(self):
        summary = _stub_summary(
            {"title": "Agentic AI systems"},
            "agentic AI cybersecurity",
        )

        self.assertEqual(
            set(summary),
            {"summary", "problem", "method", "result", "limitation"},
        )
        self.assertIn("agentic AI cybersecurity", summary["summary"])
        self.assertIn("Agentic AI systems", summary["problem"])

    def test_results_response_model_parses_high_relevance_paper(self):
        paper = ResultsPaper(
            id=uuid4(),
            title="Local MVP Paper",
            year=2026,
            venue="arXiv",
            relevance=8.5,
            novelty=7.5,
            venue_score=1.0,
            summary="A useful summary.",
            problem="Problem",
            method="Method",
            result="Result",
            limitation="Limitation",
        )
        response = ResultsResponse(papers=[paper])

        dumped = response.model_dump(mode="json")

        self.assertEqual(dumped["papers"][0]["title"], "Local MVP Paper")
        self.assertEqual(dumped["papers"][0]["relevance"], 8.5)
        self.assertEqual(dumped["papers"][0]["summary"], "A useful summary.")


if __name__ == "__main__":
    unittest.main()

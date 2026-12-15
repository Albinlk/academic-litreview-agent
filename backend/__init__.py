"""AcademicResearchAgent backend package."""

from pathlib import Path

try:
    from dotenv import load_dotenv
except ModuleNotFoundError:  # python-dotenv is optional at runtime
    load_dotenv = None

if load_dotenv is not None:
    # Load backend/.env if present. Existing environment variables win.
    load_dotenv(Path(__file__).resolve().parent / ".env", override=False)

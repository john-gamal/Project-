# Assistant API

Food-allergy information assistant (FastAPI + Gemini), grounded in the
NICE guideline CG116 (food allergy in under 19s: assessment and diagnosis).
Not a medical diagnosis tool.

## Run
    cd backend
    python -m venv .venv
    .\.venv\Scripts\Activate.ps1
    pip install -r requirements.txt
    $env:GEMINI_API_KEY = "<your key>"
    $env:GEMINI_MODEL = "<model name>"
    python -m uvicorn main:app --host 0.0.0.0 --port 8000

Source: NICE guideline CG116 (nice.org.uk). Check NICE's terms of use for reuse.

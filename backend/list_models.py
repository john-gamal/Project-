import os
from google import genai

client = genai.Client(api_key=os.environ["GEMINI_API_KEY"])
candidates = [
    "gemini-3.1-flash-lite",
    "gemini-2.5-flash-lite",
    "gemini-3.5-flash",
    "gemini-2.5-flash",
]
for name in candidates:
    try:
        r = client.models.generate_content(model=name, contents="Say OK")
        print("WORKS :", name, "->", (r.text or "").strip()[:20])
    except Exception as e:
        print("FAILED:", name, "->", str(e)[:120])
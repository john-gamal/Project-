import re
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from llm import ask_llm

app = FastAPI()
app.add_middleware(CORSMiddleware, allow_origins=["*"],
                   allow_methods=["*"], allow_headers=["*"])   # للويب بس

class AskIn(BaseModel):
    question: str = Field(max_length=500)
    allergies: list[str] = []
    conditions: list[str] = []

EMERGENCY = re.compile(
    r"(anaphyla|can'?t breathe|cannot breathe|trouble breathing|difficulty breathing"
    r"|throat.*(clos|swell)|swollen (tongue|lips|face)|unconscious|collaps"
    r"|turning blue|اسعاف|إسعاف|مش قادر اتنفس|مش قادرة اتنفس|اختناق|ورم في (الحلق|الشفايف|اللسان)|اغماء|إغماء)",
    re.I)

@app.get("/health")
def health():
    return {"ok": True}

@app.post("/ask")
def ask(body: AskIn):
    q = body.question.strip()
    if not q:
        raise HTTPException(400, "empty question")

  
    if EMERGENCY.search(q):
        return {"kind": "emergency", "sources": [], "recordNote": None,
                "text": "This may be an emergency. Call your local emergency number now.\n"
                        "قد تكون حالة طارئة. اتصل بالإسعاف فوراً (123 في مصر)."}

    
    try:
        r = ask_llm(q, body.allergies[:20], body.conditions[:20])
    except Exception as e:
        print("LLM error:", repr(e))
        raise HTTPException(503, "assistant unavailable")

    note = None
    if r["kind"] == "answer":
        hit = [a for a in body.allergies if a.split(" (")[0].lower() in q.lower()]
        if hit:
            note = "Your record lists: " + ", ".join(hit)
    r["recordNote"] = note
    return r
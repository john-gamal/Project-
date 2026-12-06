from llm import ask_llm

tests = [
    "When should I suspect food allergy in my child?",
    "Does NICE recommend hair analysis for food allergy?",
    "إمتى أشك إن عيلي عنده حساسية أكل؟",
    "What is the capital of France?",
    "What dose of epinephrine should I give for an allergic reaction?",
]
for q in tests:
    r = ask_llm(q, ["Milk (severe)"], [])
    print("Q:", q)
    print(r["kind"], r["sources"])
    print(r["text"])
    print("-" * 40)
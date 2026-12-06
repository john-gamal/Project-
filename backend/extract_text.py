from pypdf import PdfReader

reader = PdfReader("nice_cg116.pdf")
parts = []
for n, page in enumerate(reader.pages, start=1):
    text = (page.extract_text() or "").strip()
    parts.append(f"[Page {n}]\n{text}")

full = "\n\n".join(parts)
with open("guideline.txt", "w", encoding="utf-8") as f:
    f.write(full)

print("pages:", len(reader.pages))
print("characters:", len(full))
print("approx tokens:", len(full) // 4)

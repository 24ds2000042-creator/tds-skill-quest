import json
import os
import re
from fastapi import FastAPI, Query
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import PlainTextResponse

app = FastAPI()
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

STOPWORDS = {
    "where", "do", "they", "show", "how", "to", "in", "the", "a", "an",
    "is", "of", "for", "on", "and", "or", "with", "what", "which", "when",
    "can", "i", "we", "you", "does", "are", "from", "about", "this", "that",
    "lecture", "lectures", "video", "videos", "tds",
}

def load_index():
    if os.path.exists("chunks.json"):
        with open("chunks.json", "r", encoding="utf-8") as f:
            return json.load(f)
    return []

TRANSCRIPT_INDEX = load_index()

def tokenize(text: str):
    words = re.findall(r"[a-z0-9]+", (text or "").lower())
    return [w for w in words if len(w) > 1 and w not in STOPWORDS]

@app.get("/", response_class=PlainTextResponse)
@app.get("/SKILL.md", response_class=PlainTextResponse)
def skill_md():
    with open("SKILL.md", "r", encoding="utf-8") as f:
        return f.read()

@app.get("/search")
def search(q: str = Query(...)):
    terms = list(dict.fromkeys(tokenize(q)))
    if not terms:
        return {"query": q, "links": []}

    scored = []
    for item in TRANSCRIPT_INDEX:
        text_lower = item.get("text", "").lower()
        title_lower = item.get("title", "").lower()
        score = 0
        for term in terms:
            if term in text_lower:
                score += min(text_lower.count(term), 5)
            if term in title_lower:
                score += 2
        if score > 0:
            scored.append((score, item))

    scored.sort(key=lambda x: x[0], reverse=True)

    results = []
    for score, item in scored:
        v = item["v"]
        t = int(item["t"])
        if any(r["v"] == v and abs(r["t"] - t) < 150 for r in results):
            continue
        results.append({
            "v": v,
            "t": t,
            "url": f"https://www.youtube.com/watch?v={v}&t={t}s",
            "title": item.get("title", "TDS Video"),
            "snippet": item.get("text", "")[:220],
            "score": score,
        })
        if len(results) >= 5:
            break

    return {"query": q, "links": results}

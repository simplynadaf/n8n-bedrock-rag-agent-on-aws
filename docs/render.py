"""Render the README cover + section banners from brand.html (Playwright, 2x). Run: python3 docs/render.py"""
from pathlib import Path
from urllib.parse import urlencode
from playwright.sync_api import sync_playwright
HERE = Path(__file__).resolve().parent
OUT = HERE.parent / "images"; (OUT / "banners").mkdir(parents=True, exist_ok=True)
BANNERS = [
    ("what",   "01", "What It Does",            "An n8n agent that answers from your own S3 docs, with sources",   "Nova Pro only",       "teal"),
    ("live",   "02", "See It Live",             "Screenshots from the recorded take, from an empty n8n",           "real run",            "violet"),
    ("arch",   "03", "How It Works",            "Ingest into pgvector, then search first and answer",              "2 workflows",         "teal"),
    ("start",  "04", "Getting Started",         "Create the stack, start pgvector, import, ask",                   "about 15 min",        "green"),
    ("prod",   "05", "Production Choices",      "Why each node is there, and what I tested",                       "84 / 84",             "violet"),
    ("iam",    "06", "Least Privilege IAM",     "One user, five statements, nothing else",                         "s3 + bedrock",        "amber"),
    ("debug",  "07", "Troubleshooting",         "The real errors I hit while building this, and the fix",          "8 gotchas",           "amber"),
    ("faq",    "08", "FAQ",                     "Models, costs, scaling and swapping parts",                       "quick answers",       "teal"),
    ("series", "09", "Video, Article and Series", "Watch the build, read the write up, follow the n8n on AWS series", "n8n on AWS",     "violet"),
]
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={"width": 1280, "height": 640}, device_scale_factor=2)
    pg.goto(f"file://{HERE}/brand.html?w=cover"); pg.wait_for_timeout(700)
    pg.locator("#cover").screenshot(path=str(OUT / "cover.png"), omit_background=True)
    pg.set_viewport_size({"width": 1280, "height": 150})
    for slug, n, t, s, g, c in BANNERS:
        pg.goto(f"file://{HERE}/brand.html?" + urlencode({"w": "banner", "n": n, "t": t, "s": s, "g": g, "c": c})); pg.wait_for_timeout(300)
        pg.locator("#banner").screenshot(path=str(OUT / "banners" / f"{n}-{slug}.png"), omit_background=True)
    b.close()
print("rendered", OUT)

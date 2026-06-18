from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates


BASE_DIR = Path(__file__).resolve().parent
STORAGE_DIR = BASE_DIR / "storage"
SNAPSHOT_PATH = STORAGE_DIR / "seo_status.json"

app = FastAPI(title="SEO + GEO Report Builder")
app.mount("/static", StaticFiles(directory=BASE_DIR / "static"), name="static")
templates = Jinja2Templates(directory=BASE_DIR / "templates")


def load_report() -> dict[str, Any]:
    if SNAPSHOT_PATH.exists():
        return json.loads(SNAPSHOT_PATH.read_text(encoding="utf-8"))
    sample_path = STORAGE_DIR / "sample_report.json"
    return json.loads(sample_path.read_text(encoding="utf-8"))


@app.get("/admin/geo-report", response_class=HTMLResponse)
async def geo_report(request: Request, lang: str = "zh") -> HTMLResponse:
    report = load_report()
    language = "en" if lang == "en" else "zh"
    response = templates.TemplateResponse(
        "geo_report.html",
        {
            "request": request,
            "report": report,
            "lang": language,
        },
    )
    response.headers["Cache-Control"] = "no-store, no-cache, must-revalidate, max-age=0"
    response.headers["Pragma"] = "no-cache"
    response.headers["X-Robots-Tag"] = "noindex, nofollow"
    return response


@app.get("/admin/geo-report.json")
async def geo_report_json() -> dict[str, Any]:
    return load_report()

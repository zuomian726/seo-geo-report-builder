---
name: seo-geo-report-builder
description: Use when designing, building, deploying, or auditing a reusable SEO + GEO monitoring dashboard that combines Search Console metrics, crawler logs, sitemap and llms.txt health, AI crawler signals, index checks, recommendations, and post-deploy validation. Prefer Python implementations unless the target project already requires another stack.
metadata:
  short-description: Build SEO + GEO dashboards
---

# SEO + GEO Report Builder

Use this skill to build a reusable private dashboard that answers:

```text
Are SEO and GEO efforts discoverable, healthy, and improving?
```

The dashboard should be configurable for any website. Do not hard-code a brand, domain, server alias, filesystem path, or hosting panel unless the user explicitly provides those deployment details.

## Default Implementation Preference

Prefer Python for new implementations:

- FastAPI or Flask for a web dashboard
- Jinja2 templates for server-rendered HTML, or a React/Vue frontend if the repo already uses one
- Pydantic/dataclasses for report objects
- APScheduler, cron, Celery, or a system timer for recurring collection
- SQLite/PostgreSQL/JSON snapshots depending on project size

Use PHP, Node, Ruby, or another stack only when the target project already uses it or the user asks for it.

## Privacy And Indexing

This is usually an internal monitoring page, not a public SEO landing page.

Default behavior:

- Require authentication, IP allowlist, or an internal route when practical
- Send `Cache-Control: no-store, no-cache, must-revalidate, max-age=0`
- Send `X-Robots-Tag: noindex, nofollow`
- Add HTML robots meta `noindex,nofollow`
- Never expose raw private logs, credentials, form submissions, or API keys
- Keep private storage, scripts, configs, and raw logs blocked from the public web

If the user wants a public, no-login status page, explicitly call out that it should still avoid private data and usually remain `noindex`.

## Product Scope

The dashboard triangulates evidence from:

- Google Search Console performance: clicks, impressions, CTR, position, query/page/device/country/date
- Search engine crawler logs: Googlebot, Bingbot, DuckDuckBot, etc.
- AI/GEO crawler logs: OpenAI, ChatGPT-User, GPTBot, Claude, Perplexity, Applebot, Bytespider, and regional AI crawlers when observable
- Sitemap health: index sitemap, standard sitemap, image sitemap, news sitemap, hub sitemap
- `llms.txt` and AI-entry files
- Endpoint checks: robots, sitemap files, home, key hub pages, answer pages, glossary pages
- URL inspection or index-sample checks when an API or verified property is available
- Strategy recommendations and data-source caveats

Important caveat: AI/GEO platforms do not provide a single reliable official inclusion dashboard. Treat crawler visits and manual prompt tests as directional signals, not proof that an answer engine will cite the site.

## Layout Contract

Build a dense, full-screen analytics dashboard, not a marketing page.

Recommended visual language:

- Dark analytical shell with subtle grid or data texture
- Glass-like panels with restrained borders
- Accent colors for search/AI signals, typically blue/cyan plus warning colors
- Panel radius around `8-10px`
- Compact headings, tables, meters, bars, and trend charts
- No oversized marketing hero or decorative copy blocks

Recommended page structure:

1. Header: logo/name placeholder, report title, subtitle, last updated, refresh action, language switch
2. Method note: explain GSC delay and GEO evidence limitations
3. KPI row: readiness, GSC clicks, GSC impressions, SEO crawlers, AI/GEO crawlers, crawlable URLs
4. AI strategy panel: observations, next actions, experiments, alerts
5. Regional/AI model monitoring panel: optional model cards and prompt tests
6. GSC performance panel: summary metrics, daily bars, query table, page table, sitemap and inspection summary
7. Opportunity panel: query/page pairs with impressions, weak CTR, or rank 5-20
8. Country/device/search appearance/segment panels
9. Crawler trend chart and crawler family bars
10. Top crawled URLs, crawl issues, sitemap inventory, endpoint health, data-source limitations

## Required KPIs

Render at least six top-level cards:

- Readiness score
- Search clicks
- Search impressions
- SEO crawler requests in the last 24 hours
- AI/GEO crawler requests in the last 24 hours
- Crawlable/submitted URL assets

Recommended readiness formula:

```text
readiness = endpoint_score * 0.38 + asset_score * 0.34 + crawler_score * 0.28
```

Where:

- `endpoint_score`: healthy endpoint checks / total endpoint checks
- `asset_score`: sitemap coverage, hub coverage, recent content availability
- `crawler_score`: normalized recent SEO + GEO crawler activity

Keep the formula visible in code or comments so teams can tune it.

## Data Model

Shape the report into a single object before rendering. Suggested top-level keys:

```python
{
    "generated_at": "...",
    "timezone": "UTC",
    "readiness": 0,
    "scores": {"endpoint": 0, "asset": 0, "crawler": 0},
    "gsc": {...},
    "log": {...},
    "assets": {...},
    "maintenance": {...},
    "analysis": {"zh": {...}, "en": {...}},
    "model_targets": [...],
    "data_sources": [...]
}
```

Suggested collectors:

- `collect_search_console(...)`
- `summarize_access_logs(...)`
- `inventory_discovery_assets(...)`
- `run_endpoint_checks(...)`
- `sample_index_status(...)`
- `build_strategy_analysis(...)`
- `build_model_targets(...)`

Render from the report object; keep expensive reads and API calls out of the template.

## Python Architecture

For a lightweight deployable app:

```text
app/
  main.py                  # FastAPI/Flask routes
  collectors/
    search_console.py
    access_logs.py
    assets.py
    health.py
    strategy.py
  templates/
    geo_report.html
  static/
    geo_report.css
  storage/
    seo_status.json
    snapshots/
scripts/
  collect_seo_geo.py
  verify_deploy.sh
```

Recommended routes:

- `GET /admin/geo-report?lang=zh|en`
- Optional `POST /admin/geo-report/refresh` for authenticated refreshes
- Optional JSON endpoint `GET /admin/geo-report.json` for automation

For a simpler internal tool, Streamlit is acceptable, but still preserve the same module order and data-source caveats.

## Bilingual Support

Support `zh` and `en` when the user needs bilingual reporting. Default to the user's audience.

Recommended labels:

- zh title: `SEO + GEO 可视化监控`
- en title: `SEO + GEO Monitoring`

Keep translations in one dictionary or locale file. Do not scatter text across collector code.

## Collection And Scheduling

Run a recurring collector that:

- Refreshes Search Console data where credentials are available
- Parses recent access logs
- Checks discovery assets and priority URLs
- Writes a bounded status snapshot such as `storage/seo_status.json`
- Logs errors without breaking dashboard rendering

Examples:

```cron
5 * * * * cd /path/to/project && flock -n /tmp/seo-geo.lock python scripts/collect_seo_geo.py >> storage/seo-maintenance.log 2>&1
```

or use APScheduler/systemd timers in Python deployments.

Search Console data often lags 2-3 days. Show freshness notes and avoid interpreting the newest date as final.

## Crawler Classification

Classify bot families from user agents. Suggested families:

- SEO: Googlebot, Bingbot, DuckDuckBot, Yandex, Baidu, Semrush/Ahrefs if useful
- AI/GEO: GPTBot, ChatGPT-User, OAI-SearchBot, ClaudeBot, Claude-SearchBot, PerplexityBot, Applebot, Bytespider
- Regional AI: project-specific aliases for local answer engines when their crawlers are observable

Keep unknown user agents in `Other`. Do not inflate GEO metrics by treating every bot as AI traffic.

## Strategy Output

Generate concise decision support:

- Observations: what changed or what is weak
- Actions: fixes and optimizations to do next
- Experiments: prompt tests, page tests, internal-link tests, schema tests
- Alerts: crawl waste, stale sitemap, GSC lag, 4xx/5xx spikes, low CTR opportunities

Tie recommendations to evidence. Avoid generic SEO advice unless the evidence supports it.

## Verification Checklist

After deployment, verify:

- Report route returns 200 for each supported language
- No-cache and noindex headers are present
- Discovery assets return 200: `robots.txt`, sitemaps, `llms.txt`
- Private paths return 403/404
- Collector can write its status snapshot
- Scheduled collector exists and does not overlap
- Latest status snapshot has no unexplained errors
- Normal public pages remain unaffected

Use the bundled verification script as a configurable starting point:

```bash
scripts/verify_seo_geo_report.sh <ssh-host> <site-root> <public-domain> <http-host>
```

Example:

```bash
/path/to/seo-geo-report-builder/scripts/verify_seo_geo_report.sh my-server /var/www/example https://example.com example.com
```

Patch the script for the target stack when the project does not use Python-style snapshots or the default report route.

## Deployment Workflow

1. Confirm target stack, route, domain, auth model, and log locations.
2. Identify available data sources: GSC, logs, sitemap URLs, `llms.txt`, index API, analytics.
3. Build or adapt collectors first.
4. Build the report object and snapshot writer.
5. Build the dashboard layout and translations.
6. Add scheduling for the collector.
7. Add auth/noindex/no-cache/private-path protection.
8. Run endpoint and status verification.
9. Summarize what the dashboard can prove and what still needs manual validation.

## Safety Notes

- Do not publish credentials, raw logs, private submissions, emails, or API responses containing sensitive details.
- Do not hard-code a private domain or server alias in reusable code.
- Do not make GEO crawler counts sound like guaranteed AI answer citations.
- For "latest" status, always read the live status snapshot/logs before answering.

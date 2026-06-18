# SEO GEO Report Builder

Reusable Codex skill and deployment guide for building an SEO + GEO monitoring dashboard.

可复用的 Codex Skill 与部署指南，用于构建 SEO + GEO 可视化监控仪表盘。

## English

### What This Is

`seo-geo-report-builder` is a reusable skill for designing and deploying a private monitoring dashboard that combines traditional SEO signals with GEO / answer-engine observability.

It is intentionally domain-neutral. It does not assume a specific brand, hosting panel, server, or website. The preferred implementation path is Python, but the ideas can be adapted to any stack.

This repository includes both:

- A Codex skill: `SKILL.md`
- A minimal Python/FastAPI reference dashboard with reusable HTML, CSS, and JavaScript

### What The Dashboard Tracks

- Google Search Console clicks, impressions, CTR, average position, queries, pages, devices, and countries
- Search crawler activity, such as Googlebot, Bingbot, and DuckDuckBot
- AI / GEO crawler activity, such as GPTBot, ChatGPT-User, OAI-SearchBot, ClaudeBot, PerplexityBot, Applebot, and Bytespider
- Sitemap and `llms.txt` health
- Endpoint checks for robots, sitemap files, key pages, answer pages, glossary pages, and hub pages
- URL inspection or index sampling when available
- Crawl issues, search opportunities, and strategy recommendations

### Recommended Stack

For new projects, use Python:

- FastAPI or Flask for the dashboard route
- Jinja2 templates or an existing frontend framework
- Pydantic or dataclasses for report objects
- APScheduler, cron, systemd timers, Celery, or another scheduler for collection
- JSON snapshots, SQLite, or PostgreSQL for report state

### Run The Reference Dashboard

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Open:

```text
http://127.0.0.1:8000/admin/geo-report?lang=zh
http://127.0.0.1:8000/admin/geo-report?lang=en
```

The reference implementation reads `app/storage/sample_report.json`. Replace it with your own generated `seo_status.json` snapshot when deploying.

### Suggested Architecture

```text
app/
  main.py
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
scripts/
  collect_seo_geo.py
  verify_deploy.sh
```

### Dashboard Sections

The recommended page structure is:

1. Header with report title, last updated time, refresh action, and language switch
2. Method note explaining GSC delay and GEO signal limitations
3. KPI cards for readiness, clicks, impressions, SEO crawlers, AI/GEO crawlers, and crawlable assets
4. AI strategy panel with observations, actions, experiments, and alerts
5. Optional regional AI model monitoring cards
6. Search Console performance module
7. Keyword/page opportunity table
8. Country, device, search appearance, and segment panels
9. Crawler trend and crawler-family modules
10. Top crawled URLs, crawl issues, sitemap inventory, endpoint health, and source limitations

### Readiness Score

The skill recommends a simple blended score:

```text
readiness = endpoint_score * 0.38 + asset_score * 0.34 + crawler_score * 0.28
```

Where:

- `endpoint_score` measures health-check pass rate
- `asset_score` measures sitemap and hub coverage
- `crawler_score` measures recent SEO and GEO crawler activity

Tune the weights for your own business.

### Privacy Defaults

The dashboard is usually internal. Recommended defaults:

- Require authentication or IP allowlist when practical
- Use `Cache-Control: no-store`
- Use `X-Robots-Tag: noindex, nofollow`
- Block raw logs, credentials, private storage, and scripts from public access
- Treat AI crawler visits as directional evidence, not guaranteed AI answer citations

### Usage With Codex

Install or copy this skill into your Codex skills directory, then ask:

```text
Use $seo-geo-report-builder to build a Python SEO + GEO monitoring dashboard for my site.
```

or:

```text
Use $seo-geo-report-builder to audit my current SEO + GEO dashboard deployment.
```

### Verification Script

The repository includes a generic verification helper:

```bash
scripts/verify_seo_geo_report.sh <ssh-host> [site-root] [public-domain] [http-host] [report-path]
```

Example:

```bash
scripts/verify_seo_geo_report.sh my-server /var/www/example https://example.com example.com /admin/geo-report
```

The script checks project location, Python availability, scheduler hints, status snapshots, report routes, discovery assets, and private-path protection. Adapt it to your stack if needed.

## 中文

### 这是什么

`seo-geo-report-builder` 是一个可复用的 Codex Skill，用来设计和部署 SEO + GEO 监控仪表盘。

它不绑定任何具体网站、品牌、服务器、宝塔面板或文件路径。默认推荐用 Python 实现，但核心思路可以迁移到任意技术栈。

这个仓库包含两部分：

- Codex skill：`SKILL.md`
- 一个最小 Python/FastAPI 参考仪表盘，包含可复用 HTML、CSS 和 JavaScript

### 仪表盘监控什么

- Google Search Console 的点击、曝光、CTR、平均排名、关键词、页面、设备和国家
- 搜索引擎 crawler，例如 Googlebot、Bingbot、DuckDuckBot
- AI / GEO crawler，例如 GPTBot、ChatGPT-User、OAI-SearchBot、ClaudeBot、PerplexityBot、Applebot、Bytespider
- sitemap 和 `llms.txt` 健康状态
- robots、sitemap、核心页面、答案页、词汇页、专题页等端点健康检查
- 有条件时接入 URL Inspection 或索引抽样
- 抓取浪费、关键词机会和策略建议

### 推荐技术栈

新项目优先使用 Python：

- FastAPI 或 Flask 做页面路由
- Jinja2 模板，或接入项目已有前端框架
- Pydantic 或 dataclasses 定义 report object
- APScheduler、cron、systemd timer、Celery 等做定时采集
- JSON 快照、SQLite 或 PostgreSQL 存储状态

### 运行参考仪表盘

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

打开：

```text
http://127.0.0.1:8000/admin/geo-report?lang=zh
http://127.0.0.1:8000/admin/geo-report?lang=en
```

参考实现默认读取 `app/storage/sample_report.json`。正式部署时，把它替换成你自己的 `seo_status.json` 快照即可。

### 推荐目录结构

```text
app/
  main.py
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
scripts/
  collect_seo_geo.py
  verify_deploy.sh
```

### 页面模块

推荐页面结构：

1. 顶部标题、更新时间、刷新按钮、语言切换
2. 方法说明：解释 GSC 延迟和 GEO 信号局限
3. KPI 卡片：综合就绪分、点击、曝光、SEO crawler、AI/GEO crawler、可抓取资产
4. AI 策略面板：观察、动作、实验、风险提醒
5. 可选的区域 / 国产 AI 模型监控卡片
6. Google Search Console 表现模块
7. 关键词和页面机会表
8. 国家、设备、搜索外观和页面类型分布
9. crawler 趋势和 crawler 来源模块
10. 高频抓取 URL、抓取问题、sitemap 资产、端点健康、数据源限制

### 综合就绪分

Skill 推荐一个简单的综合评分：

```text
readiness = endpoint_score * 0.38 + asset_score * 0.34 + crawler_score * 0.28
```

其中：

- `endpoint_score` 表示健康检查通过率
- `asset_score` 表示 sitemap 和 hub 覆盖
- `crawler_score` 表示最近 SEO 和 GEO crawler 活跃度

可以根据业务目标调整权重。

### 隐私默认值

这个页面通常是内部监控页。推荐默认：

- 尽量加登录或 IP 白名单
- 使用 `Cache-Control: no-store`
- 使用 `X-Robots-Tag: noindex, nofollow`
- 禁止公开访问原始日志、凭据、私有存储和脚本
- AI crawler 访问只能说明有抓取信号，不能直接等同于 AI 答案引用

### 在 Codex 中使用

把这个 skill 安装或复制到 Codex skills 目录后，可以这样使用：

```text
Use $seo-geo-report-builder to build a Python SEO + GEO monitoring dashboard for my site.
```

或者：

```text
Use $seo-geo-report-builder to audit my current SEO + GEO dashboard deployment.
```

### 验证脚本

项目包含一个通用验证脚本：

```bash
scripts/verify_seo_geo_report.sh <ssh-host> [site-root] [public-domain] [http-host] [report-path]
```

示例：

```bash
scripts/verify_seo_geo_report.sh my-server /var/www/example https://example.com example.com /admin/geo-report
```

脚本会检查项目路径、Python 环境、定时任务线索、状态快照、仪表盘路由、sitemap / llms.txt，以及私有路径保护。不同技术栈可以按需调整。

## Repository Contents

```text
SKILL.md                         # Codex skill instructions
agents/openai.yaml               # Skill UI metadata
scripts/verify_seo_geo_report.sh # Generic deployment verification helper
app/main.py                      # Minimal FastAPI dashboard app
app/templates/geo_report.html    # Reusable HTML template
app/static/geo_report.css        # Reusable dashboard styles
app/static/geo_report.js         # Reusable dashboard interactions
app/storage/sample_report.json   # Example report snapshot
requirements.txt                 # Python dependencies for the reference app
```

## License

MIT

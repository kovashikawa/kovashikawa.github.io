---
layout: single                 # one-column layout
title:  "About Me"
permalink: /about/             # matches the nav link
no_metadata: true              # drop the details/date/share sidebar; socials go at top instead
author_profile: true           # shows the (now-larger) avatar + socials
toc:  false                    # turn on if the page gets long
description: "Rafael Kovashikawa, Senior Data Scientist & AI Engineer at FUSE. I build LLM systems and the checks that keep their answers honest."
header:
  og_image: /assets/images/og/about.jpg
---

<!-- Kick-off blurb -->

{% include social-icons.html %}

I'm Rafael Kovashikawa. I build LLM systems and the checks that keep their answers honest. At FUSE I work on agents and MCP servers for marketing analytics, and I own the evaluation layer behind Emet, the pipeline that checks what a model says against the data it was given. Before that I did macro and credit data science in Brazilian finance. I trained as an economist at FGV and live in Washington, DC.

<figure style="display: block; margin: 1.5em 0;">
  <img src="/assets/images/search-central-live-2026.jpg" alt="Speaking on stage at Google Search Central Live Deep Dive Europe 2026, beside a slide reading 'Spot the lie: one Search Console answer, two claims, one is wrong'" style="width: 100%; border-radius: 8px;" />
  <figcaption style="font-size: 0.85em; margin-top: 0.5em; color: var(--muted, #555555);">Search Central Live Deep Dive Europe, Barcelona, 2026, on deterministic evaluation for AI agents. Photo: Montse Busquets.</figcaption>
</figure>

I write here about what I'm building and what I'm reading.

### What I do best
* **Data Science & Modeling** · Build and ship time-series (ARIMA, VaR), tree-based and econometric models for CPI forecasts, credit risk and trading signals.
* **Data Engineering** · Build and orchestrate ETL on Airflow + Kubernetes.
* **ML in Production** · Deploy credit-risk and anomaly-detection models (FastAPI, Docker).
* **LLM Systems** · MCP servers, agent orchestration, verification of model output, RAG pipelines.

### Tech Stack
**Programming:** Python, TypeScript, JavaScript, SQL, R  
**LLM & Agents:** MCP (Model Context Protocol), Pydantic AI, LangChain, context engineering, evals  
**Data & Cloud:** Airflow, FastAPI, MongoDB, Redis, AWS, Google Cloud Platform, GitHub Actions  
**ML & Statistics:** scikit-learn, XGBoost, LightGBM, Statsmodels, NLP  
**Languages:** Native Portuguese; fluent English and Spanish

### Professional Experience
**[FUSE](https://fuse.is/) (AI Data Strategy for Marketers), Senior Data Scientist & AI Engineer**  
_Jan 2026 - Present_  
- Own the evaluation layer behind **Emet**, our LLM output verification pipeline, which checks the numbers in an answer against the JSON returned by the tools that produced it and returns a verdict of verified, partial or failed. I built the offline replay harness and the deterministic claim matcher that gate it in CI, plus the coverage rollups and the exception queue the team works from. In production since August 2026.
- Architected the enterprise **Salesforce integration** as an outbound hosted-MCP client: OAuth 2.0 + PKCE authorization flow, cross-tenant refresh-token assertions, and an untrusted-content envelope guarding against prompt injection from CRM record text. Shipped as a distributable 2GP managed package.
- Built 6 production MCP servers (Klaviyo, SEO, Salesforce, TikTok Ads, LinkedIn Ads, Exa) exposing 30+ analytics tools to LLM agents.
- Designed a multi-agent ReAct orchestration layer for three research agents: an 8-action loop gated by a complexity classifier, adaptive retry across 9 error classes, and per-datasource circuit breakers.
- Built a sandboxed executor for LLM-generated analysis code that intercepts hallucinated imports and redirects agents to the real API, so they self-repair instead of failing.
- Engineered context system across 16 agents (per-API field references, deterministic tool-routing evals) to resolve vocabulary collisions across 12+ MCP servers and cut hallucinated queries.
- Instrumented OpenTelemetry tracing and per-tool credit metering, turning LLM spend into a billable, auditable unit.


**[GYRA+](https://gyramais.com.br/), Head of Data**  
_Aug 2024 - Jan 2025_  
- Led the strategic re-architecture of data models and ETL/ELT pipelines (Python, Airflow, AWS), cutting AWS costs for the data team by **50%**.  
- Built a high-performance simulation API (FastAPI, Polars, MongoDB) deployed on Kubernetes, enabling rapid credit-portfolio stress testing.  
- Delivered a production-ready RAG pipeline (LangChain, MongoDB) that extracts and structures key information from legal documents.

**[JGP Asset Management](https://www.jgp.com.br/en/home/), Macro Data Scientist**  
_Jan 2021 - Jul 2024_  
- Sole owner of the LATAM CPI forecasts and their official-source coverage, including the models and macro dashboards behind them. On release days the number sometimes reached the desk an hour ahead of Bloomberg's.
- Engineered resilient pipelines (Python, SQL, Airflow) to ingest and curate macro datasets for trading research.  
- Developed NLP models to score Brazilian Central Bank communications and integrate sentiment into trading strategies.  
- Automated data workflows, eliminating manual steps and improving data timeliness.

**[Órama](https://orama.com.br/) (acquired by BTG Pactual), Data Analytics Intern**  
_Sep 2019 - Aug 2020_  
- Mined client data with Python and SQL, applying NLP and k-means clustering to improve investment recommendations.

**[IBM](https://www.ibm.com/), Data Operations Intern**  
_Apr 2019 - Aug 2019_
- Automated ticket-management workflows with Python, Selenium, and SQL, cutting manual entry time by **80%**.

### Education
**[MIT, Data Science & Statistics MicroMasters (edX)](https://micromasters.mit.edu/ds/)**  
_May 2024 - Feb 2026_

**[Fundação Getúlio Vargas (EPGE)](https://epge.fgv.br/en), B.Sc. Economics**  
_2017 - 2021_

### Awards

| Award | What I Built |
|-------|-------------|
| **Google Cloud AI Hackathon** (Dec 2025) | 2nd place. MedAnnotator, a multimodal medical annotation agent: MedGemma reads the image, then a Gemini pass validates it and emits structured annotations against a fixed schema. [[Post](/projects/ai/google-cloud-ai-hackathon-winner/)] [[Code](https://github.com/ODSCGoogleHackhathon/googol)] |
| **Big Data Hackathon** (Sep 2021) | XP Inc. & Microsoft Azure. Built a 14 GB big-data application on Azure. |
| **Cryptocurrency Datathon** (Sep 2020) | FGV & Ripple. ML strategies for Bitcoin trading with NLP on news and Reddit. |

----

### Outside the terminal

I was born and raised in Rio de Janeiro. I like dogs, running, and Fluminense.
<div style="display: flex; gap: 10px;">
  <img src="/assets/images/benito_sunset.jpeg" alt="Benito at sunset" style="width: 48%; border-radius: 8px;" />
  <img src="/assets/images/selfie_run.jpeg" alt="Post-run selfie" style="width: 48%; border-radius: 8px;" />
</div>

> **Need a hand with AI and data problems?**  
> Hit me on [LinkedIn](https://www.linkedin.com/in/rkovashikawa/) or open an [issue](https://github.com/kovashikawa/kovashikawa.github.io/issues) and let's chat.

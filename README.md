# SamJak AI: Agents and Workflows

Practical AI agent workflows I actually run, cleaned up so you can use them.

I'm Sam Jak. 25 years in IT, most recently as a Microsoft Global Solutions Architect, now building frontier applied AI at SamJak AI. I build agents and workflows for enterprises, entrepreneurs and law firms, mostly on Microsoft 365 and Copilot, n8n and Grok Bot.

No hype here. Each item is one real workflow: what it does, what you need to run it, and the files.

## Starters

| # | Item | What it does |
|---|---|---|
| 1 | [Design a Grok Bot](skills/design-grok-bot/SKILL.md) | Scopes a new AI agent: a few questions, one job, a list of things it must never do, and a test run before it goes live. |
| 2 | [Last 30 days brief](skills/last30-brief/SKILL.md) | Builds a one-page brief on a topic, company or prospect from the last 30 days of Reddit, Hacker News, X and the web, using free sources only. |
| 3 | [GHL + Email Webhook Pipeline (demo)](workflows/n8n/ghl-email-webhook-pipeline-demo.json) | n8n: a CRM deal moves to Closed Won, gets validated, drafts a deal-won email in Outlook, updates the opportunity and posts a Slack status. Uses fictional sample data. |
| 4 | [Daily AI News Gatherer](workflows/n8n/daily-ai-news-gatherer.json) | n8n: pulls AI news from RSS feeds, scores the stories, has an LLM write short video scripts and captions, and sends a daily summary to Telegram. |
| 5 | [Email Triage, Phase 1 (read-only)](workflows/n8n/email-triage-phase1-read-only.json) | n8n: reads unread Gmail and Outlook mail, labels each message (urgent, needs reply, FYI and so on), drafts replies only where a real person is waiting, and reports to Telegram. Nothing is sent. |
| 6 | [Domain Health Daily](workflows/n8n/domain-health-daily.json) + [n8n health check](workflows/n8n/n8n-health.sh) | n8n: daily DNS-over-HTTPS checks of SPF, DKIM, DMARC, MX and blocklists for your sending domains. The bash script checks that n8n itself is up, without using an LLM, and alerts only when something is wrong. |
| 7 | [Copilot prompts that actually work](workflows/m365-copilot/copilot-prompts-guide.md) + [Outlook unread scan](workflows/m365-copilot/outlook-unread-scan.ps1) | 10 copy-ready Microsoft 365 Copilot and Copilot Studio prompts, plus a read-only PowerShell script that exports unread Outlook inbox messages for triage. |
| 8 | [Intake Speed Scorecard](templates/intake-speed-scorecard.md) + [Monthly Intake Re-Test Report](templates/monthly-intake-retest-report.md) | Grade how fast a business or firm answers phone, web form, email and chat inquiries, with a fix for every gap, and track the change month to month. |

## Folders

| Folder | What you'll find |
|---|---|
| `agents/` | Agent designs and prompts. |
| `skills/` | Reusable agent skills (step-by-step playbooks an AI agent follows). |
| `workflows/n8n/` | n8n workflow exports (JSON) you can import, with credentials removed. |
| `workflows/m365-copilot/` | Microsoft 365 Copilot prompts, PowerShell helpers and Copilot Studio patterns. |
| `templates/` | Documents and scorecards. |
| `rebuilds/` | My own rebuilds of ideas and patterns I've learned in communities and courses, rebuilt on my stack. Credit is given where an idea came from someone else. |
| `bot-templates/` | Shareable bot templates with personal data removed. |
| `scripts/` | Helpers, including the scrub check that runs before anything is published here. |

## Ground rules for this repo

- Everything here is scrubbed: no keys, tokens, client names, personal details or internal paths.
- Community and course material is never copied. Items in `rebuilds/` are my own implementations, or links to open-source projects with credit.
- Examples use made-up sample data and `example.com` placeholders. Replace `YOUR_...` values with your own.

## Use it

Pick an item, read its folder README, and swap in your own accounts and sample data. n8n files import from **Workflows > Import from File**; then attach your own credentials. Skills are markdown instructions you can hand to your agent.

## License

[MIT](LICENSE). Copyright (c) 2026 Sam Jak / SamJak AI.

## Work with me

If you want one of these built for your business or firm, find me at [samjak.ai](https://samjak.ai).

Sam

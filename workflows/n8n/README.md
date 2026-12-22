# n8n workflows

Import a `.json` file from **Workflows > Import from File**, then attach your own credentials wherever a node shows a `YOUR_..._CREDENTIAL` placeholder. Replace any `YOUR_...` chat, channel or workflow IDs and `example.com` domains with your own.

| File | What it does | You need |
|---|---|---|
| [ghl-email-webhook-pipeline-demo.json](ghl-email-webhook-pipeline-demo.json) | CRM deal-stage webhook to validation, Outlook draft, opportunity update (demo sandbox at httpbin.org) and Slack status. Click **Run Demo** to use the fictional sample deal. | Outlook, Slack and GoHighLevel webhook (optional) |
| [daily-ai-news-gatherer.json](daily-ai-news-gatherer.json) | Scheduled RSS pull, story scoring, LLM script writing, Telegram delivery and error alerts. | Anthropic API (header auth), Telegram |
| [email-triage-phase1-read-only.json](email-triage-phase1-read-only.json) | Reads up to 5 recent unread messages from Gmail and Outlook, triages each with an LLM, and posts the result to Telegram. Read-only: nothing is sent or changed in the mailbox. | Gmail, Outlook, OpenAI, Telegram |
| [domain-health-daily.json](domain-health-daily.json) | Daily SPF, DKIM, DMARC, MX and blocklist checks over DNS-over-HTTPS. Edit the domain and IP lists in **Build queries** and **Evaluate**. The last node writes to a status workflow; point it at yours or delete it. | Nothing (public DNS) |
| [n8n-health.sh](n8n-health.sh) | Bash health check for a self-hosted n8n: container, UI and health endpoints, API, failed executions in the last 24 hours, SSL expiry, disk and RAM. Uses no LLM and alerts a Slack-compatible webhook only when something is wrong. Set `N8N_URL`, `N8N_HOST_NAME` and `ALERT_WEBHOOK_URL` in `/etc/n8n-health.env`. | Docker host running n8n |

Credential IDs, webhook IDs, saved run data and account details were removed from these exports.

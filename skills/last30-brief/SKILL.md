---
name: last30-brief
description: >-
  Use when someone wants a free 30-day research brief on a topic, company, or
  prospect, for example before a sales call, built from Reddit, Hacker News,
  X and the web with no paid keys or cookies.
---
# Last 30 days brief (free)

Read only. Nothing is posted, sent or followed.

## Credit
This skill is my own lightweight playbook for a 30-day brief. The idea of researching "the last 30 days" across community sources is inspired by Matt Van Horn's open-source [last30days-skill](https://github.com/mvanhorn/last30days-skill) (MIT License). No code from that project is included here. If you want a deeper multi-source engine, use that project directly and follow its license.

## Rules
- Free sources only: Reddit public feeds, the Hacker News Algolia API, X search, and web search/fetch. No browser cookies, session tokens or paid keys.
- Never follow, like, reply, DM or post.
- Prospects: public business info only. No confidential, internal or customer data.
- Nothing goes into outreach until the owner approves the message.

## Steps
1. **Reddit + HN (optional helper script).** If you have a helper script that pulls recent Reddit and HN posts, run it with a 2 to 3 word query, for example:
   `python3 scripts/last30.py "<topic>" --n 10 --out briefs/last30-<slug>-YYYY-MM-DD.json`
   No script is bundled with this skill. Without one, do it by hand: fetch `https://www.reddit.com/search.json?q=<topic>&sort=top&t=month` and `https://hn.algolia.com/api/v1/search?query=<topic>`, and keep posts from the last 30 days. Run one query for the company and one for the problem space. If Reddit blocks the request, fall back to its RSS feed (`https://www.reddit.com/search.rss?q=<topic>&sort=top&t=month`).
2. **X:** search X for the company handle, owner name and topic over the last 30 days. Note links, dates and engagement.
3. **Web:** search "<company> news", "<company> reviews", "<topic> 2026", and read the site and press coverage. Items from the last 30 days go in Recent, older ones in Background.
4. **Brief (one page, plain voice, no em dashes):** what it is (2 lines); last 30 days, 5 to 8 dated linked items; complaints and questions; a possible angle plus a draft opener; gaps. Every claim linked, with times in one stated time zone.
5. Save the brief to your briefs folder and hand it to the owner. Never contact the prospect.

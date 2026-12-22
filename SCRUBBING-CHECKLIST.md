# Pre-publish scrubbing checklist

Run this on every file before it goes into the public repo, then run `scripts/scrub-check.sh`. The script catches patterns; this list catches meaning. A file ships only when both pass and Sam has signed off.

## 1. Secrets and credentials
- [ ] No API keys, tokens, passwords, webhook secrets, OAuth client secrets, private keys or connection strings.
- [ ] No `.env` files, credential exports, cookie or session files.
- [ ] n8n exports: remove the `credentials` block on every node (keep only the credential type), remove `webhookId`, `pinData`, `staticData`, execution data, and any hardcoded header values like `Authorization` or `X-API-Key`.
- [ ] Replace real webhook URLs, tenant URLs and instance hostnames with placeholders such as `https://your-n8n.example.com/webhook/...`.
- [ ] Check git history too if a file was ever committed with a secret.

## 2. People and personal data
- [ ] No personal or family details: no names of family members, schools, workplaces, home addresses, or personal phone numbers.
- [ ] No email addresses or phone numbers of real people. Use `name@example.com` and `555-0100` style samples.
- [ ] No customer, lead or prospect lists, and no real names inside sample data, screenshots or logs.
- [ ] Screenshots and images checked by eye for names, emails, notifications and browser tabs.

## 3. Clients and employers
- [ ] No client names, client domains, or details that identify a client.
- [ ] The Am Law 25 law firm is never named. Refer to it only as "an Am Law 25 law firm", and only if the reference is needed at all.
- [ ] No Microsoft internal, NDA or customer information. Public docs and Sam's own work only.
- [ ] No pricing, contracts or amounts tied to a specific client.

## 4. Internal paths, IDs and infrastructure
- [ ] No box or agent paths (`/home/box/...`, `/cursor/stores/...`, `/workspace/...`), no local user folders, no server paths.
- [ ] No internal IDs: n8n workflow or credential IDs, Notion database or page IDs, GHL location or contact IDs, Slack channel IDs, Google Sheet IDs, VPS IPs, SSH key paths.
- [ ] No internal bot routing, approval chains, fleet rules or status logs.

## 5. Ownership, copyright and community terms
- [ ] The item is Sam's own work, or it is open source and its license allows sharing (keep the license and credit).
- [ ] Nothing copied from paid or members-only Skool communities, courses or downloads: no files, prompts, templates, transcripts or lesson text.
- [ ] Ideas learned in a community are published only as Sam's own rebuilt implementation, written from scratch on his stack, or as a credited link to an open-source repo.
- [ ] Material licensed "members only" or "proprietary" stays out, even if it is on the box.
- [ ] Third-party skills adapted for Sam (for example coach or creator material) are not republished; write a fresh version instead.

## 6. Positioning and voice
- [ ] Positioning: frontier applied AI; "25 years in IT, most recently as a Microsoft Global Solutions Architect" or "ex-Microsoft" is fine.
- [ ] Never describe Sam with the "leading" + "expert" superlative.
- [ ] No outdated lines such as "I work at Microsoft".
- [ ] Plain, direct, no hype.

## 7. Final gates
- [ ] `bash scripts/scrub-check.sh .` exits 0.
- [ ] A person reads the diff end to end.
- [ ] Sam approves the exact files before the repo is created, made public, or pushed to. Creating or publishing a public repo is a publishing gate.

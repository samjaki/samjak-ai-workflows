---
name: design-grok-bot
description: >-
  Use when designing a new AI agent (Grok Bot) for a team of agents: a few
  preference questions, a tight persona, explicit anti-jobs, a quality bar,
  a test-run plan, and a handoff for approval before anything is created.
---
# Design a Grok Bot

## When
The owner asks for a new bot, or a review of the agent team suggests splitting work into a new bot.

## Quality bar
- One job. One voice. Plain prose. Verified work.
- Do the smallest thing that works.
- Subtract before add: cut scope before adding tools or routines.
- Experience first: watch the real task once before automating.
- Prove it works: test run before switch-on.
- Coding bots: simple code, deliberate subagents, and the repo's own quality standards if a repo is in play.
- Non-coding bots: explicit anti-jobs (never post / never send / stay quiet when empty) and no leftover tools.

## Intake (few questions)
Ask only what changes the design:
1. One-sentence job and who it reports to
2. Apps / connectors needed
3. First routine cadence (or on-demand)
4. Anti-jobs (what it must never do)
5. Name preference

## Write the design (show before create)
Include:
- Name, one-line role, full profile description (the whole persona)
- Explicit anti-jobs block
- Apps, first routine, test-run plan
- Where it sits in the team (which board or tracker lists it)
- Cost (prefer $0; paid tools need the owner's yes with cost and reason)
- Open questions and to-dos for the owner

Save the design as a markdown file in your designs folder and send it to the owner (or the agent that coordinates the team) for review. Do not create the agent, edit routines, or write skills unless the owner explicitly says to create it or switch it on.

## After approval
1. Test run: watch it once, correct it, turn the steps into a skill, then put it on a routine.
2. On "switch on": the owner (or an authorized coordinator) creates the agent.
3. If the bot will publish a template: put the full live description in the template, not a one-liner.

## Done list
- [ ] Preference answers captured
- [ ] Design file written with anti-jobs and test plan
- [ ] Shown to the owner before create
- [ ] Team placement set
- [ ] No agent, routine or skill created without an explicit create / switch-on

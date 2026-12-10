# Learning guide

This guide takes you from an empty repo to a deployed, security-gated Azure landing zone in 12 weeks. Every step is written so that **you** type and run things and understand why.

## How each step is laid out

| Part | What it's for |
| --- | --- |
| **Why** | The concept and why it matters in real projects or for AZ-305 |
| **Do** | Commands and code to type yourself |
| **Check** | A command whose output proves the step worked |
| **Self-check** | One or two questions to answer out loud before moving on |
| **Common mistakes** | What usually goes wrong, so you recognise it |
| **Learn more** | Official docs for going deeper |

## Using it with Claude Code

1. Open this repo folder in a Claude Code session. Claude reads `CLAUDE.md` and acts as a tutor: it explains, you type, it checks.
2. Say: **"Let's start the next step."** Claude finds the first unticked step in `docs/progress.md`.
3. Useful phrases:
   - "Explain that differently", if a concept didn't land.
   - "Quiz me on this week", before a gate.
   - "Review my code", after you've written a file.
   - "Just do it for me", when you're short on time and only want the explanation afterwards.
4. Phases 2–4 are outlines. When you reach them, Claude writes the detailed lesson in the same format first, then teaches from it.

## Files

- Phase 1 (detailed): [week 1](phase-1/week-01-setup.md) · [week 2](phase-1/week-02-first-module.md) · [week 3](phase-1/week-03-testing-and-ci.md)
- Phase 2 outline: [phase-2-outline.md](phase-2-outline.md)
- Phase 3 outline: [phase-3-outline.md](phase-3-outline.md)
- Phase 4 outline: [phase-4-outline.md](phase-4-outline.md)
- Progress tracker: [../progress.md](../progress.md)

## Ground rules

- **No Azure account until Phase 4.** Everything before that runs locally and in GitHub Actions.
- **Public repo, no secrets.** Never commit `.tfvars`, subscription IDs, keys or tokens.
- **Never use work credentials or your employer's tenant** for this project.
- **Versions move.** Where the guide pins a version, check the latest stable release first (`pre-commit autoupdate` handles the hooks).

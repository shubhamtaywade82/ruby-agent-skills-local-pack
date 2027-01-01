# Does the agent kit help? Results from December 31, 2026

> Note: The benchmark evidence referenced below (`frozen/`, `diffs/`, `out/`, `map.json`, `scores.json`, `labels.json`, `usage.json`, `v1/`, `start-app.zip`, `proof/`) is not included in this local execution pack; this file is the results summary only.

> Scope: this file summarizes the December 31, 2026 agent-kit benchmark (guides and agent kit), not the Pass 7E4 Ruby runtime certification. For runtime evidence and the conditional G3 decision, see [`evaluation/history/pass7e4/report/README.md`](../../evaluation/history/pass7e4/report/README.md).

**Yes, on this small test, after one fix.** With the first version the code was safer and better tested but heavier, and
by the rule set beforehand that was "no clear difference". With the fixed version the kit side won all four blind
reviews. This is a small sample with one strong model, so it is a sign and not proof.

## How it was tested

- 3 features (refunds, ticket holds, sales reports) on one small Rails API. Same prompt, same model, separate copies.
- 6 runs without the kit, 6 with version 1, then 4 with the fixed version 2 (refunds and holds only).
- 80 hidden specs, prompts and scoring rules were written and hashed before any agent ran (`frozen/`).
- 10 blind reviews: each saw four changes under letters, without test results or any word about a kit.

"Without the kit" means what `rails new` gives: RuboCop Omakase, Brakeman, bundler-audit and `bin/ci`.

## Numbers

| | Without | Version 1 | Without | Version 2 |
|---|---|---|---|---|
| Features compared | all 3 | all 3 | refunds, holds | refunds, holds |
| Runs | 6 | 6 | 4 | 4 |
| Hidden specs failed | 1 of 160 | 0 of 160 | 1 of 104 | 0 of 104 |
| Blind score: correct | 3.62 | 4.12 | 3.94 | 4.38 |
| Blind score: readable | 4.42 | 3.96 | 4.12 | 4.50 |
| Blind score: simple | 4.33 | 3.58 | 3.88 | 4.06 |
| Blind score: easy to change | 3.92 | 4.25 | 3.88 | 4.50 |
| Blind score: specs | 3.50 | 4.75 | 3.62 | 4.75 |
| **Average of the five** | **3.96** | **4.13** | **3.89** | **4.44** |
| Tokens for each run | 169,000 | 196,000 | 170,000 | 208,000 |
| Minutes for each run | 3.3 | 5.1 | 3.3 | 6.4 |

Scores go from 1 to 5. Compare only neighbours: columns 1 and 2 come from one set of reviews, 3 and 4 from another.

- **Serious bugs.** 2 of the 6 runs without the kit could act twice: one could refund a buyer twice when a job ran twice
  (a hidden spec caught it), one could send the monthly email twice after a lost connection (only the reviewers caught
  it). The reviewers found no bug of that kind in the 10 runs with the kit.
- **Specs with real threads:** 1 of 6 runs without the kit, 10 of 10 with it.

## Which rules helped

- **"Two requests at once" in the list of cases.** It put a real race spec in every run.
- **"Work that must happen has a row that shows it is still waiting."** Every refund and report run with the kit could
  pick up lost work. Without it, 1 of 4 could.
- **"A missing secret stops the app at boot."** 4 of 4 refund runs with the kit, 0 of 2 without.
- **Claim, call outside the transaction, record.** Every refund and email run with the kit claimed first. Without it, one
  run kept a transaction open while it sent mail, and that is the run that could send the email twice.

## Which rules did not help

- **No difference:** loading records through the owner, SQL allowlists, N+1, time zones, constraints on references, HTTP
  timeouts, no HTTP in a transaction for refunds. This model did these without being told. They may matter for a weaker
  model.
- **Made it worse in version 1:** the rules about states and adapters. One refund run stored six states where the
  request had three, and wrapped the vendor's answer in an extra value class. Simplicity fell from 4.33 to 3.58.

**The fix.** Store a state only if code acts on it differently. An adapter returns plain values. Each error answer
stands once. Read your diff once as a stranger and remove what the request would not miss. One more rule came from a bug
on the kit side: read only the signed body of a webhook, because `params` also holds the unsigned query string.

**Still open in version 2.** Refund code is still a little less simple than without the kit (3.88 against 4.12). One of
the two hold runs returned the old hold when the same key came with another quantity, without an error. No earlier run
did that.

## What is untested

- **A new feature with version 2.** The fix came from flaws in these same features, so its result is flattering.
- Sales reports with version 2.
- Weaker or other models, other agents (Cursor, Codex, agy), a large old codebase, long tasks, frontend code.
- Which guide sections the agents opened. Their transcripts were not available.
- The GitHub workflow itself. The same steps ran through `bin/ci`.
- Ruby 3.4 and 4, Rails 8.2, MySQL, SQLite, Minitest.

I wrote the kit, the features and the hidden specs, so they share my view of what matters. All agents and reviewers were
the same model. Two version 2 runs shared a machine, and one saw a few lines of the other's code in a process list; it
says it used none of it.

## Found in the guides

The first three were fixed after the test, on December 31 (handbook 1.3, design patterns 1.4). The runs used the
earlier text. The fourth is still open.

- **Handbook appendix C** turns on `Rails/SkipsModelValidations`, which reports the atomic `update_all` that Handbook 19
  recommends. Suggested: allow `update_all`, `insert_all` and `upsert_all`.
- **Handbook 27.3** says "Enqueue jobs after commit" without the exception that 17.2 gives.
- **Patterns 14.2** asks for two real cases before any pattern and also for an adapter for every service. The adapter
  should be named as the exception.
- **Handbook 26.4** leaves an unclear payment to a person forever. Three of the four agents that read the kit chose to
  look it up and send again after 10 to 60 minutes. That is your decision, because it trades a stuck payment for a small
  risk of paying twice.

## Files

`frozen/` prompts, hidden specs, scoring rules, hashes. `diffs/` what each agent wrote. `out/` hidden spec results.
`map.json` which run had the kit. `scores.json`, `labels.json` review scores. `usage.json` tokens, tool calls,
milliseconds. `v1/AGENTS.md` the first version. `start-app.zip` the starting app. `proof/` scripts and output that show
each check failing on bad code and passing on good code.

# Working in this repository

## Commands

- Setup: `bin/setup --skip-server`
- Specs: `bundle exec rspec`
- Everything CI runs: `bin/ci`

## How to work

1. Read the code you will change, and its specs. Follow its conventions. If they conflict with a rule here: correct
   behavior and safe data come first, then this repository's conventions, then this file.
2. List the cases before you write code: success, invalid input, limits, each outside call failing, the same request
   twice, two requests at once, another user's record. Write specs from the request, not from your code.
3. If the change stores money or state, or calls another system, also decide which state moves are allowed and what
   happens when each step fails. If the request leaves open something that changes behavior, ask. If you cannot ask,
   take the safer choice and say so.
4. Find your task in the table below and print that section with `bin/guide`. Read nothing else from the guides.
5. Read your whole diff once as a stranger. Remove every class, state, option, value object and one-line wrapper that
   the request would not miss, and every rule or error answer that stands twice.
6. Finish with `bin/ci` and show its result. Never skip, delete or loosen a check to make it pass.

## Rules

**Keep it simple**
- Build only what was asked: no extra options, layers, settings or endpoints.
- Look in Ruby, Active Support and this repository before writing a helper. Keep each business rule and each error
  answer in one place, and change that place.
- Put a rule on the model that owns the data. Add a class only when it has a name and a job of its own: a workflow
  across several models or an outside system, a complex query, a value with rules.
- Use a design pattern only when two real cases exist today. The one exception is an adapter: every outside service
  gets one, even when there is only one service.
- An adapter is one class that returns plain values. Add a value object or an error class only when a caller treats it
  differently.
- Store a state or a column only when the code acts on it differently. One timestamp (`sent_at`) often replaces two
  states.
- When two versions are correct, keep the one that is easier to read, even if it is longer.

**Make it readable**
- Name things by meaning, with units (`timeout_seconds`). Name classes after a concept or an operation (`OrderRefund`),
  never `*Service`, `*Manager`, or a pattern.
- One job per method, checks first, one return type. Predicates end in `?`. No boolean flag arguments.
- Comment only on why. Do not cite this file or rule names in comments.

**Check once, in the right layer**
- Validate input where it enters: params, files, ENV, webhooks, API responses. Bound numbers, lengths and page sizes.
- After that, trust it. Before adding a `nil?`, `blank?` or `&.`, name the layer that already guarantees the value.
- Required, unique, reference and money rules also go in the database. That is not a second check: validations give
  messages, constraints protect data.

**Never hide a failure**
- A failed call is not an empty result: never answer it with `nil`, `[]`, `0` or `false`. Rescue named errors only, and
  only to do something useful. A fallback is allowed where the caller can work without the answer and can tell.
- Raise on unknown states, types and keys.

**Data that stays right under load**
- Read-then-write needs one atomic `UPDATE`, a row lock or a unique index. Decide inside the lock, on reloaded data.
  Lock rows in a fixed order.
- No HTTP, mail or `sleep` inside a transaction. Claim in a transaction, call outside it, record the result in another.
- Enqueue jobs after commit. The one exception: with the queue in the app's own database, a job that must not be lost
  may be enqueued inside the transaction, with `enqueue_after_transaction_commit` off for that job.
- Every job can run twice and can stop at any line. Work that must happen has a row that shows it is still waiting.
- A timeout means "unknown", not "failed". Before repeating anything that costs money, look up what happened.
- Accepted is not done. Use a separate state until the other side confirms.
- Every migration works while the old code is still running.

**Safe by default**
- Load records through their owner, and test with two users. List the fields you accept and the fields you return.
- User input never becomes SQL, a column name, a method name or a shell command. Use an allowlist.
- Check a webhook's signature on the raw body, and read only that body. `params` also holds the unsigned query string.
- A missing secret stops the app at boot. Log ids and event names, never personal data, tokens or whole payloads.

**One kind of change per pull request**
- Moving code and changing behavior are separate pull requests. The one that moves code also deletes what it replaced.

## Where to look

`bin/guide handbook 17.3` prints one section. `bin/guide handbook` lists the sections of a guide.

| Your task | Read |
|---|---|
| New feature with money, states or another system | `architecture 5`, then `handbook 13.4` |
| Decide where code goes | `handbook 12.1` |
| Endpoint or controller | `handbook 14` |
| Access rules | `handbook 31` |
| Is this check needed? | `handbook 10` |
| Pay, refund, or anything that must happen at most once | `handbook 26.4`, `architecture 6.7` |
| Call an outside service | `handbook 18.1`, `handbook 8.4`, `production 14` |
| Receive webhooks | `architecture 9.2` |
| Job | `handbook 17`, for scheduled jobs also `handbook 33` |
| Two requests can race | `postgresql 11.6`, `handbook 41.3` |
| New table or column type | `postgresql 4` |
| Migration on a live table | `postgresql 12.2`, `handbook 16` |
| Slow query, N+1 or index | `postgresql 5.2`, `postgresql 9` |
| Report with totals | `postgresql 5.4`, `postgresql 5.6` |
| List with pages | `postgresql 13.1` |
| Dates and time zones | `handbook 43` |
| Email | `handbook 46` |
| File upload or import | `handbook 47`, `postgresql 6.4` |
| Cache | `handbook 32` |
| Refactoring | `handbook 24.1`, `design-patterns 9.1` |
| Considering a pattern | `design-patterns 2`, `design-patterns 3` |
| Old code without tests | `handbook 40` |
| Module boundaries, `packs/` | `architecture 7.2` |
| Many customers' data in one database | `architecture 10.2`, `architecture 10.4` |
| Change a published API | `architecture 11.2` |
| Production problem (never run commands there yourself) | `production 4` |
| Repair data | `production 17` |
| Reviewing a change | `handbook 28` |

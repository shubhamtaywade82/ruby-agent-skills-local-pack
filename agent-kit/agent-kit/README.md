# Agent kit for Ruby and Rails

One short rules file for coding agents, the checks that enforce what a tool can check, and a way to open a single
section of the five guides instead of all of them.

| File | What it does |
|---|---|
| `AGENTS.md` | The rules, and a table from your task to the guide section. `CLAUDE.md` only points to it |
| `bin/guide` | `bin/guide handbook 17.3` prints one section |
| `config/rubocop/kit.yml`, `cops/` | 26 checks for mistakes, 8 of them written for this kit. No formatting rules |
| `spec/support/agent_kit.rb` | Fails a spec that calls HTTP or sends mail inside a transaction. Helpers for threads and query counts |
| `spec/kit/database_rules_spec.rb` | Every `_id` column has a foreign key and an index. Jobs are sent after commit |
| `config/initializers/strong_migrations.rb` | Stops migrations that lock a live table or break running code |
| `config/ci.rb`, `.github/` | The same steps on your machine and on GitHub, and a pull request template |

Tested with Rails 8.1.4.1, Ruby 3.3.6, PostgreSQL 16, RSpec and RuboCop 1.93. It needs PostgreSQL and RSpec.

## Copying

```bash
./install.sh path/to/your/app path/to/the/five/guides
```

`agent-kit.zip` already holds the guides, so there the second path is `docs/guides`.

It copies the guides to `docs/guides` of your app and never overwrites a file. It lists the ones you must merge by hand.

## After copying

**1. Gems.** Add these to the `Gemfile` if they are missing, then run `bundle install`:

```ruby
gem "strong_migrations"

group :development, :test do
  gem "brakeman", require: false
  gem "bundler-audit", require: false
  gem "rspec-rails"
  gem "rubocop-rails", require: false
  gem "webmock"
end
```

For a new app without specs, also run `bin/rails generate rspec:install`.

**2. RuboCop.** Add this to `.rubocop.yml`, under any `inherit_gem`:

```yaml
inherit_from:
  - config/rubocop/kit.yml
```

List the models that everyone may read, such as products, under `PublicModels` in `config/rubocop/kit.yml`.

**3. Jobs.** Add this to `ApplicationJob`:

```ruby
self.enqueue_after_transaction_commit = true
```

**4. Specs.** In `spec/rails_helper.rb`, add `require "webmock/rspec"` under `require "rspec/rails"`, and turn on the
line that loads `spec/support`. WebMock has to come first.

**5. Commands.** Check the three commands at the top of `AGENTS.md`. In a new app, replace the `config/ci.rb` and
`.github/workflows/ci.yml` that `rails new` made by the kit's. Then run `bin/ci`. A new app can fail at once on a real
finding: on Dec 31, 2026 `rails new` still installed `image_processing` 1.14, which has a critical hole. Update it to
2.0.3 or later, or remove it.

## In an existing app

Do the steps above, then:

1. **Record the old offenses,** so that only new code is checked:

   ```bash
   bundle exec rubocop --auto-gen-config --auto-gen-only-exclude --exclude-limit 10000 --no-auto-gen-timestamp
   ```

   Then move the `.rubocop_todo.yml` line in `.rubocop.yml` below `config/rubocop/kit.yml`. RuboCop puts it on top, where
   the kit's checks are not loaded yet, and then stops with "unrecognized cop".

2. **Check new migrations only.** Set `StrongMigrations.start_after` to the version of your newest migration.
3. **Run `bundle exec rspec spec/kit`.** Fix each missing foreign key or index, or list the column with a reason in
   `no_foreign_key`.
4. **Run your specs.** A `NoIoInTransaction::Error` is a real call inside a transaction. Fix it before you go on.
5. **Merge your own `AGENTS.md`.** Keep your commands and project facts, and paste "How to work", "Rules" and "Where to
   look" under them. Where your conventions differ, change the rule instead of keeping both.
6. The setting for jobs changes when jobs are sent. Read `bin/guide handbook 17.2` first if your queue lives in the
   app's own database.

## What no tool checks

These still need a reviewer or a good spec: names that mean something, one job per method, no needless class or layer,
the right place for a rule, locks and races, jobs that are safe to run twice, a timeout treated as "unknown", migrations
that work with the old code in every case, and whether the change does what was asked. The pull request template lists
them. RuboCop sees a call inside a transaction only when both stand in the same block, and the spec guard only when a
spec runs that code.

## Conflicts between the guides, and how they are settled here

| The guides say | This kit says |
|---|---|
| Enqueue after commit (Handbook 27.3), except for a queue in the app's own database (17.2) | After commit. The one exception is named |
| No pattern without two real cases (Patterns 14.2), an adapter for every vendor (27.3, 14.2) | An adapter is the one exception |
| Delete the old code in the same piece of work (Patterns 14.2), moving and changing are separate pull requests (Architecture 16.2) | The pull request that moves code deletes what it replaced. Behavior changes go in another |
| Prefer atomic `update_all` (Handbook 19), and a RuboCop baseline that reports it (appendix C) | `update_all`, `insert_all` and `upsert_all` are allowed |
| Do not turn errors into `nil` (27.3), use `Rails.error.handle` (Production 22.2) | A fallback is allowed where the caller can work without the answer and can tell |

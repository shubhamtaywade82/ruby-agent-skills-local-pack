# Sample apps for [ruby-rails-architecture.md](../../docs/guides/ruby-rails-architecture.md)

`app/` is the worked example (sections 6 to 11 and 14). `app-after-split/` adds section 13.

Needs a patched Ruby (3.3.14, 3.4.13, 4.0.10 or later; tested on 3.3.6, 3.4.13 and 4.1.0), PostgreSQL 16+ (tested on 16 and 19) and an ordinary (not superuser) database role. On Ruby 4.1 the `pg` gem compiles from source, so it needs the libpq headers (`libpq-dev` on Debian and Ubuntu).

    psql -c "CREATE ROLE slots LOGIN CREATEDB PASSWORD 'slots' NOSUPERUSER NOBYPASSRLS;"

The role and password are for local use only (config/database.yml). Then, in either folder:

    bundle install
    bin/rails db:create db:test:prepare
    bundle exec rspec
    bin/packwerk validate && bin/packwerk check

No Rails credentials are included; development and test do not need them.

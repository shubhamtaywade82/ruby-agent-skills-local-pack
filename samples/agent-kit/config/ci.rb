# Run with bin/ci. GitHub runs the same steps from .github/workflows/ci.yml.

CI.run do
  step "Setup", "bin/setup --skip-server"
  step "Style and rules", "bundle exec rubocop"
  step "Security: code", "bundle exec brakeman --quiet --no-pager --exit-on-warn --exit-on-error"
  step "Security: gems", "bundle exec bundler-audit check --update"
  step "Guide links", "bin/guide --check"
  step "Specs", "bundle exec rspec"
end

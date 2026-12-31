# Stops migrations that would lock a live table or break the code that is still running.
# In an existing app, set this to the newest migration's version, so only new ones are checked.
StrongMigrations.start_after = 0

# Give up instead of blocking every other query behind a waiting ALTER TABLE.
StrongMigrations.lock_timeout = 5.seconds
StrongMigrations.statement_timeout = 1.hour

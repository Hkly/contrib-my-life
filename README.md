# Contrib My Life

Track habits with contribution graphs inspired by GitHub's. Create graphs, log activity for each day, and pick the colors.

## Stack

- Ruby 3.4.13 (see `.ruby-version`) and Rails 8.1
- PostgreSQL
- Hotwire (Turbo and Stimulus) with importmap
- Tailwind CSS
- Email and password authentication from the Rails 8 authentication generator, plus a sign-up page
- Solid Cache, Solid Queue, and Solid Cable, all stored in the primary database

## Local setup

```sh
brew install postgresql@17
brew services start postgresql@17
rbenv install 3.4.13

bin/setup        # installs gems, prepares the database, and starts the dev server
```

After the first setup, start the app with `bin/dev`, then open http://localhost:3000.

## Tests and checks

```sh
bin/rails test
bin/rubocop
bin/brakeman
```

## Deploying to Heroku

Heroku provides one Postgres database through `DATABASE_URL`. The Solid Cache, Queue, and Cable tables are normal migrations in `db/migrate`, so they live in that same database. The `release` phase in the `Procfile` runs the migrations.

```sh
heroku create contrib-my-life
heroku addons:create heroku-postgresql:essential-0
heroku config:set RAILS_MASTER_KEY="$(cat config/master.key)"
heroku config:set SOLID_QUEUE_IN_PUMA=true      # run background jobs inside the web dyno
heroku config:set APP_HOST=contrib-my-life.herokuapp.com
git push heroku main
```

Password reset emails need an email provider in production. Configure `config.action_mailer.smtp_settings` in `config/environments/production.rb` (for example, with a Heroku email add-on) before you rely on password resets.

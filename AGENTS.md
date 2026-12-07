# Repository Guidelines

## Project Structure

Rails models and associations live in `app/models`, request handling in `app/controllers`, and ERB templates in `app/views`. Routes in `config/routes.rb` nest bookmark and review creation under lists. Stimulus controllers live in `app/javascript/controllers`, with JavaScript dependencies pinned in `config/importmap.rb`. Images and Bootstrap/SCSS styles live in `app/assets`. Database migrations, schema, and movie seeds live in `db/`. RSpec examples live in `spec/models`, `spec/controllers`, and `spec/routing`.

## Local Development

Use Ruby 3.3.5 from `.ruby-version` and start PostgreSQL locally. See `config/database.yml` for development and test database names.

- `bin/setup` installs bundle dependencies and prepares the database. Initial setup can run the movie seed import, which requires network access. Rerunning `bin/rails db:seed` clears existing movies before importing them.
- `bin/rails server` starts the app at `http://localhost:3000`.
- `bin/rails db:migrate` applies pending migrations. Include the resulting `db/schema.rb` changes with your migration.
- `bundle exec rspec` runs the test suite against the PostgreSQL test database.

## Coding Style

Use two-space indentation and match the surrounding code. Use `snake_case` for Ruby files and methods and `PascalCase` for classes. Implement all JavaScript behavior using Stimulus controllers in `app/javascript/controllers`, with filenames such as `star_rating_controller.js`. Register new page or component SCSS partials in the corresponding `_index.scss`. The repository has no configured linter or formatter.

## Testing

Name RSpec files `*_spec.rb` and require `rails_helper` for Rails examples. Add focused cases for changed validations, controller behavior, or routes. Run individual files with `bundle exec rspec spec/models/bookmark_spec.rb`. No numeric coverage threshold is configured.

## Commits and Pull Requests

The available Git history contains a single `Initial commit`. Use concise, descriptive commit subjects. In pull requests, summarize the change, list the checks you ran, and link the relevant issue when one exists. Include screenshots for visible changes and call out any database or configuration steps.

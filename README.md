# UniVibe Backend

Rails API backend for the UniVibe React Native app.

## Stack

- Ruby 3.2.2
- Rails 8.1 API-only app
- PostgreSQL
- JWT auth
- BCrypt password hashing
- Rack CORS
- Solid Queue / Cache / Cable for production defaults

## Core domains

- University and campus-scoped users
- Email verification codes for onboarding
- User profiles
- Discovery swipes and automatic match creation
- Conversations and messages
- Campus posts
- Campus events and RSVPs
- Reports / moderation foundation

## API surface

- `POST /api/v1/auth/send_verification_code`
- `POST /api/v1/auth/verify_code`
- `POST /api/v1/auth/register`
- `POST /api/v1/auth/login`
- `GET /api/v1/universities`
- `GET /api/v1/me`
- `PATCH /api/v1/me`
- `GET /api/v1/discover`
- `POST /api/v1/discover/swipes`
- `GET /api/v1/matches`
- `GET /api/v1/conversations`
- `GET /api/v1/conversations/:id`
- `POST /api/v1/conversations/:conversation_id/messages`
- `GET /api/v1/campus_posts`
- `POST /api/v1/campus_posts`
- `GET /api/v1/campus_events`
- `POST /api/v1/campus_events`
- `POST /api/v1/campus_events/:id/rsvp`

## Local setup

1. Use the Ruby version from `.ruby-version`.
2. Install gems:

```bash
~/.rbenv/shims/bundle install
```

3. Start PostgreSQL locally.
4. Export environment variables from `.env.example` or your shell:

```bash
export DATABASE_URL=postgresql://localhost/univibe_backend_development
export CORS_ORIGINS=*
```

5. Prepare the database:

```bash
~/.rbenv/shims/bundle exec rails db:prepare
```

6. Seed baseline data:

```bash
~/.rbenv/shims/bundle exec rails db:seed
```

7. Start the API:

```bash
~/.rbenv/shims/bundle exec rails server -p 3000
```

## Import Indian colleges

For bulk higher-education institution import, use the AISHE workbooks and run:

```bash
~/.rbenv/shims/bundle exec rails universities:reset_catalog
~/.rbenv/shims/bundle exec rails universities:import_india_downloads
~/.rbenv/shims/bundle exec rails universities:apply_priority_filter
```

- Imported colleges are available in the database.
- After `apply_priority_filter`, only curated Tier 1 and Tier 2 campuses appear in the admin event college selector.
- Mobile onboarding only exposes colleges with `onboarding_enabled = true` and a verified `email_domain`.
- This lets you import the full India campus list first, then gradually enable verified campuses for signup.

## Admin panel

- URL: `http://127.0.0.1:3000/admin`
- Default development credentials:

```bash
ADMIN_USERNAME=admin
ADMIN_PASSWORD=password123
```

- You can override them from your shell before booting Rails:

```bash
export ADMIN_USERNAME=your_admin_username
export ADMIN_PASSWORD=your_strong_password
```

## Notes

- In development, `send_verification_code` returns `preview_code` in the JSON response so mobile onboarding can be tested without an email provider.
- `register` expects the `signup_token` returned by `verify_code`.
- The app is campus-scoped through `university_id`.
- This backend is ready for the next production step: real email delivery, APNS/FCM push, image upload, moderation workflows, and admin tooling.

# i10 Ruby SDK

Ruby and Rails library for the [i10](https://i10.tech) API.

Documentation: [https://docs.i10.tech](https://docs.i10.tech)

## Install

Via RubyGems:

```bash
gem install i10
```

Or in your `Gemfile`:

```ruby
gem "i10"
```

Requires Ruby 3.2 or later.

## Setup

Create an API key in the [i10 Console](https://dash.i10.tech) and set `I10_API_KEY` in your environment, or assign it directly:

```ruby
require "i10"

I10.api_key = ENV["I10_API_KEY"]
```

You can also use a configuration block or a callable for dynamic keys:

```ruby
I10.configure do |config|
  config.api_key = -> { ENV["I10_API_KEY"] }
end
```

## Usage

Send an email:

```ruby
require "i10"

I10.api_key = ENV.fetch("I10_API_KEY")

email = I10::Emails.send({
  from: "Acme <hello@example.com>",
  to: ["ada@example.com"],
  subject: "Hello world",
  html: "<strong>It works.</strong>"
})

puts "Email #{email[:id]} sent"
```

Send a batch of emails:

```ruby
require "i10"

I10.api_key = ENV.fetch("I10_API_KEY")

result = I10::Batch.send([
  {
    from: "Acme <hello@example.com>",
    to: ["ada@example.com"],
    subject: "Hello",
    html: "<p>First email</p>"
  },
  {
    from: "Acme <hello@example.com>",
    to: ["grace@example.com"],
    subject: "Hello",
    html: "<p>Second email</p>"
  }
])

puts result[:data]
```

Verify a webhook signature:

```ruby
require "i10"

I10::Webhooks.verify(
  payload: raw_body,
  headers: {
    webhook_id: request_headers["webhook-id"],
    webhook_timestamp: request_headers["webhook-timestamp"],
    webhook_signature: request_headers["webhook-signature"]
  },
  webhook_secret: ENV.fetch("I10_WEBHOOK_SECRET")
)
```

`I10::Webhooks.verify` accepts both `webhook_*` and `svix_*` header keys, and secrets with `i10_whsec_`, `whsec_`, or no prefix.

Handle API errors:

```ruby
require "i10"

begin
  I10::Emails.get("missing-id")
rescue I10::Error::NotFoundError => e
  warn "Not found (#{e.code} #{e.name}): #{e.message}"
rescue I10::Error => e
  warn "API error (#{e.code} #{e.name}): #{e.message}"
end
```

## Rails ActionMailer

Configure the delivery method in `config/environments/production.rb`:

```ruby
config.action_mailer.delivery_method = :i10
```

Set your API key in an initializer (`config/initializers/i10.rb`):

```ruby
I10.api_key = ENV["I10_API_KEY"]
```

## Rails ActionMailbox

Configure Action Mailbox to use the i10 ingress:

```ruby
config.action_mailbox.ingress = :i10
```

Point an `email.received` webhook at `https://example.com/rails/action_mailbox/i10/inbound_emails` and store the webhook signing secret in `action_mailbox.i10_signing_secret` (Rails encrypted credentials) or `I10_INGRESS_SIGNING_SECRET`.

## Configuration

| Environment variable | Ruby configuration | Default |
| -------------------- | ------------------ | ------- |
| `I10_API_KEY` | `I10.api_key` | (required) |
| `I10_BASE_URL` | `I10::Request::BASE_URL` | `https://api.i10.tech/` |
| `I10_INGRESS_SIGNING_SECRET` | `action_mailbox.i10_signing_secret` | (required for ActionMailbox) |

## Feature availability

These work today on the API: emails, batches, domains, API keys, templates, webhooks, suppressions, logs, and usage.

The SDK also includes methods for contacts, segments, topics, broadcasts, automations, events, inboxes, received emails, OAuth grants, security checks, domain claims, connect links, and Forge. Until the API supports them, they return an error, usually `not_found`.

## Releasing

Update `VERSION` in `lib/i10/version.rb`. When that change reaches `main`, CI runs the test suite, checks RuboCop, builds the gem, and publishes it to RubyGems using trusted publishing.

## License

MIT License. See [LICENSE](./LICENSE).

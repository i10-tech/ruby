# frozen_string_literal: true

require_relative "../lib/i10"

raise if ENV["I10_API_KEY"].nil?

I10.api_key = ENV["I10_API_KEY"]

params = {
  "from": "onboarding@example.com",
  "to": ["delivered@example.com"],
  "subject": "Hello from I10 (Ruby SDK) - Scheduled",
  "html": "<strong>Hello, from I10 (Ruby SDK)</strong>",

  # ISO 8601 format, you can get that in Ruby with
  # DateTime.now.iso8601(3)
  "scheduled_at": "2024-09-05T11:52:01.858Z",
}

email = I10::Emails.send(params)
puts(email)

update_params = {
  "email_id": email[:id],
  "scheduled_at": "2024-11-05T11:52:01.858Z",
}

updated_email = I10::Emails.update(update_params)
puts(updated_email)

canceled = I10::Emails.cancel(updated_email[:id])
puts(canceled)
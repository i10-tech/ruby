# frozen_string_literal: true

require_relative "../lib/i10"
require "stringio"
require "base64"

raise if ENV["I10_API_KEY"].nil?

I10.api_key = ENV["I10_API_KEY"]

file = IO.read(File.join(File.dirname(__FILE__), "../resources/invoice.pdf"))

params = {
  "from": "onboarding@example.com",
  "to": ["delivered@example.com"],
  "text": "heyo",
  "subject": "Hello with base 64 encoded attachment",
  "attachments": [
    {
      "filename": "invoice.pdf",
      "content": Base64.encode64(file).to_s
    },
  ]
}

sent = I10::Emails.send(params)
puts sent

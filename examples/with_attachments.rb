# frozen_string_literal: true

require_relative "../lib/i10"
require "stringio"

raise if ENV["I10_API_KEY"].nil?

I10.api_key = ENV["I10_API_KEY"]

file = IO.read(File.join(File.dirname(__FILE__), "../resources/invoice.pdf"))

params = {
  "from": "onboarding@example.com",
  "to": ["delivered@example.com"],
  "text": "heyo",
  "subject": "Hello with attachment",
  "attachments": [
    {
      "filename": "invoice.pdf", # local file
      "content": file.bytes # make sure to use .bytes() here
    },
    {
      "path": "https://example.com/invoice.pdf",
      "filename": "from_external_path.pdf"
    }
  ]
}

sent = I10::Emails.send(params)
puts sent

inline_attachment_params = {
  "from": "onboarding@example.com",
  "to": ["delivered@example.com"],
  "html": "<p>This is an email with an <img width=100 height=40 src=\"cid:image\" /> embed image</p>",
  "subject": "I10 Ruby SDK inline attachment example",
  "attachments": [
    {
      "path": "https://example.com/logo.png",
      "filename": "i10-wordmark-black.png",
      "content_id": "image"
    }
  ]
}

sent = I10::Emails.send(inline_attachment_params)
puts sent
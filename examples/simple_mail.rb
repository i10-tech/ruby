# frozen_string_literal: true

require_relative "../lib/i10"

raise if ENV["I10_API_KEY"].nil?

I10.api_key = ENV["I10_API_KEY"]

params = {
  "from": "onboarding@example.com",
  "to": ["delivered@example.com"],
  "subject": "Hello from I10 Ruby SDK",
  "text": "test",
  "tags": {
    "country": "br"
  }
}

# With Idempotency
puts "Sending email with Idempotency key:"
email = I10::Emails.send(params, options: { idempotency_key: "123" })
puts(email)

# Without Idempotency
puts "Sending email without Idempotency key:"
email = I10::Emails.send(params)
puts(email)

email = I10::Emails.get(email[:id])
puts(email[:id])

# List emails
puts "\n=== Listing Emails ==="

# List all emails with default limit (20)
puts "Listing all emails:"
emails = I10::Emails.list

puts "Total emails: #{emails[:data].length}"
puts "Has more: #{emails[:has_more]}"

emails[:data].each do |e|
  puts "  - #{e["id"]}: #{e["subject"]} (#{e["last_event"]})"
end

# List with custom limit
puts "\nListing with limit of 5:"
limited_emails = I10::Emails.list(limit: 5)

puts "Retrieved #{limited_emails[:data].length} emails"

# Example of pagination (if you have more than 5 emails)
if limited_emails["has_more"] && limited_emails["data"].last
  last_id = limited_emails["data"].last["id"]
  puts "\nGetting next page after ID: #{last_id}"
  next_page = I10::Emails.list(limit: 5, after: last_id)
  puts "Next page has #{next_page["data"].length} emails"
end

attachments = I10::Emails::Attachments.list(email_id: email[:id])

puts "Total attachments: #{attachments[:data].length}"
puts "Has more: #{attachments[:has_more]}"

if attachments[:data] && !attachments[:data].empty?
  attachments[:data].each do |attachment|
    puts "\n  Attachment:"
    puts "    ID: #{attachment[:id]}"
    puts "    Filename: #{attachment[:filename]}"
    puts "    Size: #{attachment[:size]} bytes"
    puts "    Content Type: #{attachment[:content_type]}"
  end

  # Retrieve details for the first attachment
  puts "\n=== Retrieving Single Attachment ==="
  attachment_id = attachments[:data].first[:id]
  puts "Retrieving attachment: #{attachment_id}"

  attachment = I10::Emails::Attachments.get(
    id: attachment_id,
    email_id: email[:id]
  )

  puts "\nAttachment Details:"
  puts "  ID: #{attachment[:id]}"
  puts "  Filename: #{attachment[:filename]}"
  puts "  Size: #{attachment[:size]} bytes"
  puts "  Content Type: #{attachment[:content_type]}"
  puts "  Download URL: #{attachment[:download_url]}"
  puts "  Expires At: #{attachment[:expires_at]}"
else
  puts "No attachments found for this email"
end

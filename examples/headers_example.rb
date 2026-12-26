# frozen_string_literal: true

require "i10"

I10.api_key = ENV["I10_API_KEY"]

# Send an email
params = {
  from: "onboarding@example.com",
  to: ["delivered@example.com"],
  subject: "Hello World with Headers",
  html: "<p>This example demonstrates accessing response headers</p>"
}

response = I10::Emails.send(params)

puts "Email ID: #{response[:id]}"
puts "Response keys: #{response.keys.inspect}"

puts "\nResponse Headers:"
puts "  Content-Type: #{response.headers['content-type']}"
puts "  All headers: #{response.headers.keys.inspect}"

# Common use cases for headers:
# - Rate limiting information
if response.headers['ratelimit-remaining']
  puts "  Rate Limit Remaining: #{response.headers['ratelimit-remaining']}"
end

# - Response metadata
if response.headers['date']
  puts "  Response Date: #{response.headers['date']}"
end

puts "\n✓ Email sent successfully with ID: #{response[:id]}"

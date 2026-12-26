# frozen_string_literal: true

require_relative "../lib/i10"

raise if ENV["I10_API_KEY"].nil?

I10.api_key = ENV["I10_API_KEY"]

template_params = {
  name: "welcome-notification",
  alias: "welcome",
  from: "Acme <onboarding@example.com>",
  subject: "Welcome to Acme, {{{name}}}!",
  reply_to: "support@example.com",
  html: "<h1>Hello {{{name}}} {{{surname}}}!</h1><p>You are {{{age}}} years old.</p>",
  text: "Hello {{{name}}} {{{surname}}}!\n\nYou are {{{age}}} years old.",
  variables: [
    {
      key: "name",
      type: "string",
      fallback_value: "John"
    },
    {
      key: "surname",
      type: "string",
      fallback_value: "Doe"
    },
    {
      key: "age",
      type: "number",
      fallback_value: 25
    }
  ]
}

template = I10::Templates.create(template_params)
puts "Created template: #{template[:id]}"
puts

puts "Publishing the template..."
published = I10::Templates.publish(template[:id])
puts "Published template: #{published[:id]}"
puts

puts "Sending email with template (using fallback values)..."
email_params_simple = {
  from: "onboarding@example.com",
  to: ["delivered@example.com"],
  template: {
    id: template[:id]
  }
}

email_simple = I10::Emails.send(email_params_simple)
puts "Sent email: #{email_simple[:id]}"
puts

puts "Sending email with template and custom variables..."
email_params = {
  from: "onboarding@example.com",
  to: ["delivered@example.com"],
  template: {
    id: template[:id],
    variables: {
      name: "Alice",
      surname: "Smith",
      age: 30
    }
  }
}

email = I10::Emails.send(email_params)
puts "Sent email: #{email[:id]}"
puts

puts "Sending batch emails with template..."
batch_params = [
  {
    from: "onboarding@example.com",
    to: ["user1@example.com"],
    template: {
      id: template[:id],
      variables: {
        name: "Bob",
        surname: "Johnson",
        age: 25
      }
    }
  },
  {
    from: "onboarding@example.com",
    to: ["user2@example.com"],
    template: {
      id: template[:id],
      variables: {
        name: "Carol",
        surname: "Williams",
        age: 35
      }
    }
  }
]

batch_emails = I10::Batch.send(batch_params)
puts "Sent batch emails:"
batch_emails[:data].each do |email_data|
  puts "  - #{email_data['id']}"
end
puts

puts "Sending email using template alias..."
email_with_alias = {
  from: "onboarding@example.com",
  to: ["delivered@example.com"],
  template: {
    id: "welcome",  # Using alias instead of UUID
    variables: {
      name: "Dave",
      surname: "Brown",
      age: 40
    }
  }
}

email_alias = I10::Emails.send(email_with_alias)
puts "Sent email using alias: #{email_alias[:id]}"
puts

puts "Cleaning up..."
removed = I10::Templates.remove(template[:id])
puts "Removed template: #{removed[:id]} (Deleted: #{removed[:deleted]})"
puts

puts "=== Example completed successfully! ==="

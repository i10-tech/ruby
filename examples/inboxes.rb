# frozen_string_literal: true

require_relative "../lib/i10"
require "base64"

raise if ENV["I10_API_KEY"].nil?

I10.api_key = ENV["I10_API_KEY"]

inbox = I10::Inboxes.create({ email_address: "support@acme.com", name: "Customer Support" })
inbox_id = inbox[:id]
puts "created inbox: #{inbox_id}"

puts "inbox: #{I10::Inboxes.get("support@acme.com")[:email_address]}"
puts "inboxes: #{I10::Inboxes.list(limit: 10)[:data].length}"

I10::Inboxes.update({ inbox_id: inbox_id, from_name: "Ada from Support" })

I10::Inboxes::Agent.update({ inbox_id: inbox_id, tone: "concise_casual", actions: ["draft_reply"] })
puts "agent tone: #{I10::Inboxes::Agent.get({ inbox_id: inbox_id })[:tone]}"

label = I10::Inboxes::Labels.create({ inbox_id: inbox_id, name: "Urgent", color: "#E93D82" })
I10::Inboxes::Labels.update({ inbox_id: inbox_id, label_id: label[:id], color: "#F76B15" })
puts "labels: #{I10::Inboxes::Labels.list({ inbox_id: inbox_id })[:data].length}"

threads = I10::Inboxes::Threads.list({ inbox_id: inbox_id, folders: %w[inbox sent], read: false })
puts "unread threads: #{threads[:data].length}"

found = I10::Inboxes::Threads.search({ inbox_id: inbox_id, query: "refund", has_attachment: false })
puts "search results: #{found[:data].length}"

if (thread_id = threads[:data].first&.dig("id"))
  I10::Inboxes::Threads.update({ inbox_id: inbox_id, thread_id: thread_id, read: true })
  thread_labels = I10::Inboxes::Threads::Labels.add({ inbox_id: inbox_id, thread_id: thread_id, labels: [label[:id]] })
  puts "thread labels: #{thread_labels[:data].length}"

  emails = I10::Inboxes::Threads::Emails.list({ inbox_id: inbox_id, thread_id: thread_id })
  email_id = emails[:data].last["id"]
  ids = { inbox_id: inbox_id, thread_id: thread_id, email_id: email_id }

  puts "subject: #{I10::Inboxes::Threads::Emails.get(ids)[:subject]}"

  reply = I10::Inboxes::Threads::Emails.reply({ **ids, text: "Thanks, we are on it." })
  puts "reply sent: #{reply[:id]}"

  forward = I10::Inboxes::Threads::Emails.forward({ **ids, to: ["delivered@example.com"], text: "Please check this one." })
  puts "forward sent: #{forward[:id]}"

  I10::Inboxes::Threads.update({ inbox_id: inbox_id, thread_id: thread_id, remove_label_ids: [label[:id]] })
  I10::Inboxes::Threads.update({ inbox_id: inbox_id, thread_id: thread_id, folder: "archive" })
  I10::Inboxes::Threads.remove({ inbox_id: inbox_id, thread_id: thread_id })
end

draft = I10::Inboxes::Drafts.create({
  inbox_id: inbox_id,
  to: ["delivered@example.com"],
  subject: "Hello",
  attachments: [{ filename: "notes.txt", content: Base64.strict_encode64("Hello"), content_type: "text/plain" }]
})
I10::Inboxes::Drafts.update({ inbox_id: inbox_id, draft_id: draft[:id], text: "Hello from the inbox." })
stored = I10::Inboxes::Drafts.get({ inbox_id: inbox_id, draft_id: draft[:id] })
puts "draft subject: #{stored[:subject]}, attachments: #{stored[:attachments].length}"
puts "drafts: #{I10::Inboxes::Drafts.list({ inbox_id: inbox_id })[:data].length}"

sent = I10::Inboxes::Drafts.send({ inbox_id: inbox_id, draft_id: draft[:id] })
puts "draft sent: #{sent[:id]}"

discarded = I10::Inboxes::Drafts.create({ inbox_id: inbox_id, subject: "Never sent" })
I10::Inboxes::Drafts.remove({ inbox_id: inbox_id, draft_id: discarded[:id] })

I10::Inboxes::Labels.remove({ inbox_id: inbox_id, label_id: label[:id] })
I10::Inboxes.remove(inbox_id)
puts "removed inbox: #{inbox_id}"

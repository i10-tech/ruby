# frozen_string_literal: true

require_relative "../lib/i10"

raise if ENV["I10_API_KEY"].nil?

I10.api_key = ENV["I10_API_KEY"]

def get_log
  log = I10::Logs.get("3d4a472d-bc6d-4dd2-aa9d-d3d11b549e55")
  puts log
end

def list
  logs = I10::Logs.list
  puts logs
end

def list_paginated
  logs = I10::Logs.list({ limit: 10, after: "log_id_here" })
  puts logs
  puts "Has more: #{logs[:has_more]}" if logs[:has_more]
end

get_log
list
# list_paginated

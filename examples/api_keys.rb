# frozen_string_literal: true

require_relative "../lib/i10"

raise if ENV["I10_API_KEY"].nil?

I10.api_key = ENV["I10_API_KEY"]

def create
  params = {
    name: "name"
  }
  key = I10::ApiKeys.create(params)
  puts key
end

def list
  keys = I10::ApiKeys.list
  puts keys
end

def list_paginated
  # List with pagination parameters
  paginated_keys = I10::ApiKeys.list({ limit: 10, after: "key_id_here" })
  puts "Paginated response:"
  puts paginated_keys
  puts "Has more: #{paginated_keys[:has_more]}" if paginated_keys[:has_more]
end

def remove
  key = I10::ApiKeys.create({name: "t"})
  puts "created api key id: #{key[:id]}"
  I10::ApiKeys.remove key[:id]
  puts "removed #{key[:id]}"
end

create
# list
# remove

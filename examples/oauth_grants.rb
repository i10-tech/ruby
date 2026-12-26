# frozen_string_literal: true

require_relative "../lib/i10"

raise if ENV["I10_API_KEY"].nil?

I10.api_key = ENV["I10_API_KEY"]

def list
  grants = I10::OAuthGrants.list
  puts grants
end

def list_paginated
  paginated_grants = I10::OAuthGrants.list({ limit: 10, after: "grant_id_here" })
  puts "Paginated response:"
  puts paginated_grants
  puts "Has more: #{paginated_grants[:has_more]}" if paginated_grants[:has_more]
end

def revoke
  grant = I10::OAuthGrants.revoke("oauth_grant_id_here")
  puts grant
end

list
# list_paginated
# revoke

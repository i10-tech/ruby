# frozen_string_literal: true

require_relative "../lib/i10"

raise if ENV["I10_API_KEY"].nil?

I10.api_key = ENV["I10_API_KEY"]

def create
  params = {
    name: "example@example.com",
    region: "us-east-1",
    custom_return_path: "outbound",
  }
  domain = I10::Domains.create(params)
  puts domain

  I10::Domains.remove domain[:id]
  puts "deleted #{domain[:id]}"
end

def create_with_tracking
  params = {
    name: "example@example.com",
    region: "us-east-1",
    tracking_subdomain: "links",
  }
  domain = I10::Domains.create(params)
  puts "open_tracking: #{domain[:open_tracking]}"
  puts "click_tracking: #{domain[:click_tracking]}"
  puts "tracking_subdomain: #{domain[:tracking_subdomain]}"
  puts domain

  I10::Domains.remove domain[:id]
  puts "deleted #{domain[:id]}"
end

def get
  domain = I10::Domains.create({name: "test"})
  puts "created domain id: #{domain[:id]}"

  retrieved = I10::Domains.get domain[:id]
  puts "retrieved domain: #{retrieved[:id]}"
  puts retrieved

  I10::Domains.remove retrieved[:id]
  puts "deleted #{retrieved[:id]}"
end

def update
  domain = I10::Domains.create({name: "test"})
  puts "created domain id: #{domain[:id]}"

  params = {
    id: domain[:id],
    open_tracking: false,
    click_tracking: false,
    tls: "enforced",
    tracking_subdomain: "links",
  }
  updated = I10::Domains.update(params)
  puts "updated domain: #{updated[:id]}"
  puts updated
end

def list
  domains = I10::Domains.list
  puts domains

  # Example with pagination
  paginated_domains = I10::Domains.list({ limit: 20, before: "domain_id_here" })
  puts "Paginated domains (limit 20, before domain_id_here):"
  puts paginated_domains
end

def remove
  domain = I10::Domains.create({name: "test"})
  puts "created domain id: #{domain[:id]}"
  I10::Domains.remove domain[:id]
  puts "deleted #{domain[:id]}"
end

def verify
  domain = I10::Domains.create({name: "test2"})
  puts "created domain id: #{domain[:id]}"

  I10::Domains.verify domain[:id]
  puts "verified #{domain[:id]}"

  I10::Domains.remove domain[:id]
  puts "deleted #{domain[:id]}"
end

create
create_with_tracking
get
update
list
remove
verify

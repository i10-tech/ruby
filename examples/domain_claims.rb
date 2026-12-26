# frozen_string_literal: true

require_relative "../lib/i10"

raise if ENV["I10_API_KEY"].nil?

I10.api_key = ENV["I10_API_KEY"]

def claim_domain
  params = {
    name: "example.com",
    region: "us-east-1"
  }
  claim = I10::Domains::Claims.create(params)
  puts "Created domain claim: #{claim[:id]}"
  puts "Status: #{claim[:status]}"

  record = claim[:record]
  puts "Add this TXT record to prove ownership: #{record[:name]} = #{record[:value]}" if record

  # Get: poll the claim until the TXT record has been added and verification can run.
  retrieved = I10::Domains::Claims.get(claim[:domain_id])
  puts "Retrieved domain claim status: #{retrieved[:status]}"

  # Verify: trigger asynchronous DNS verification and ownership transfer.
  verified = I10::Domains::Claims.verify(claim[:domain_id])
  puts "Verification triggered, claim status: #{verified[:status]}"
end

claim_domain

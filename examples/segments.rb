# frozen_string_literal: true

require_relative "../lib/i10"

raise if ENV["I10_API_KEY"].nil?

I10.api_key = ENV["I10_API_KEY"]

def example
  params = {
    name: "New Segment One",
  }
  segment = I10::Segments.create(params)
  puts "Created new segment: #{segment[:id]}"

  I10::Segments.get(segment[:id])
  puts "retrieved segment id: #{segment[:id]}"

  segments = I10::Segments.list
  puts segments

  # Example with pagination
  paginated_segments = I10::Segments.list({ limit: 5 })
  puts "Paginated segments (limit 5):"
  puts paginated_segments

  I10::Segments.remove segment[:id]
  puts "deleted #{segment[:id]}"
end

example
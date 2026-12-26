# frozen_string_literal: true

# backwards compatibility
require "i10/emails"

module I10
  # Client class.
  class Client
    include I10::Emails

    attr_reader :api_key

    def initialize(api_key)
      raise ArgumentError, "API Key is not a string" unless api_key.is_a?(String)

      @api_key = api_key
    end
  end
end

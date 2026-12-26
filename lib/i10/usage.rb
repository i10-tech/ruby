# frozen_string_literal: true

module I10
  # usage api wrapper
  module Usage
    class << self
      # https://docs.i10.tech/api-reference/usage/get-usage
      def get
        path = "usage"
        I10::Request.new(path, {}, "get").perform
      end
    end
  end
end

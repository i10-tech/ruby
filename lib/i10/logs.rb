# frozen_string_literal: true

module I10
  # logs api wrapper
  module Logs
    class << self
      # https://docs.i10.tech/api-reference/logs/retrieve-log
      def get(log_id = "")
        path = "logs/#{log_id}"
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/logs/list-logs
      def list(params = {})
        path = I10::PaginationHelper.build_paginated_path("logs", params)
        I10::Request.new(path, {}, "get").perform
      end
    end
  end
end

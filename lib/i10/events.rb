# frozen_string_literal: true

module I10
  # events api wrapper
  module Events
    class << self
      # https://docs.i10.tech/api-reference/events/create-event
      def create(params = {})
        I10::Request.new("events", params, "post").perform
      end

      # https://docs.i10.tech/api-reference/events/get-event
      # identifier can be a UUID or an event name (e.g. "user.signed_up")
      def get(identifier = "")
        path = "events/#{CGI.escape(identifier.to_s)}"
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/events/update-event
      def update(params = {})
        identifier = params[:identifier]
        path = "events/#{CGI.escape(identifier.to_s)}"
        payload = params.reject { |k, _| k == :identifier }
        I10::Request.new(path, payload, "patch").perform
      end

      # https://docs.i10.tech/api-reference/events/delete-event
      # identifier can be a UUID or an event name (e.g. "user.signed_up")
      def remove(identifier = "")
        path = "events/#{CGI.escape(identifier.to_s)}"
        I10::Request.new(path, {}, "delete").perform
      end

      # https://docs.i10.tech/api-reference/events/send-event
      #
      # @param params [Hash] the event to send
      # @param options [Hash] additional options for the request
      # @option options [String] :idempotency_key Optional idempotency key
      def send(params = {}, options: {})
        I10::Request.new("events/send", params, "post", options: options).perform
      end

      # https://docs.i10.tech/api-reference/events/list-events
      def list(params = {})
        path = I10::PaginationHelper.build_paginated_path("events", params)
        I10::Request.new(path, {}, "get").perform
      end
    end
  end
end

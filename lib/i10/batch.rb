# frozen_string_literal: true

module I10
  # Module responsible for wrapping Batch email sending API
  module Batch
    class << self
      # Send a batch of emails
      #
      # @param params [Array<Hash>] Array of email parameters (max 100 emails)
      # @param options [Hash] Additional options for the request
      # @option options [String] :idempotency_key Optional idempotency key
      # @option options [String] :batch_validation Batch validation mode: "strict" (default) or "permissive"
      #   - "strict": Entire batch fails if any email is invalid
      #   - "permissive": Sends valid emails and returns errors for invalid ones
      #
      # @return [Hash] Response with :data array and optional :errors array (in permissive mode)
      #
      # @example Send batch with strict validation (default)
      #   I10::Batch.send([
      #     { from: "sender@example.com", to: ["recipient@example.com"], subject: "Hello", html: "<p>Hi</p>" }
      #   ])
      #
      # @example Send batch with permissive validation
      #   response = I10::Batch.send(emails, options: { batch_validation: "permissive" })
      #   # response[:data] contains successful email IDs
      #   # response[:errors] contains validation errors with index and message
      #
      # https://docs.i10.tech/api-reference/emails/send-batch-emails
      def send(params = [], options: {})
        path = "emails/batch"
        payload = I10::AttachmentNormalizer.normalize_batch(params)

        I10::Request.new(path, payload, "post", options: options).perform
      end
    end
  end
end

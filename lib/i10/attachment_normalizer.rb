# frozen_string_literal: true

require "base64"

module I10
  # Normalizes email attachment content to strict single-line Base64 strings.
  module AttachmentNormalizer
    BASE64_MULTILINE_PATTERN = %r{\A[A-Za-z0-9+/\r\n]+=*[\r\n]*\z}
    private_constant :BASE64_MULTILINE_PATTERN

    class << self
      def normalize_email(params)
        return params unless params.is_a?(Hash)

        key = attachment_key(params)
        return params unless key && params[key].is_a?(Array)

        params.merge(key => params[key].map { |attachment| normalize_attachment(attachment) })
      end

      def normalize_batch(emails)
        return emails unless emails.is_a?(Array)

        emails.map { |email| normalize_email(email) }
      end

      private

      def attachment_key(params)
        return :attachments if params.key?(:attachments)
        return "attachments" if params.key?("attachments")

        nil
      end

      def normalize_attachment(attachment)
        return attachment unless attachment.is_a?(Hash)

        key = content_key(attachment)
        return attachment unless key

        normalized = normalize_content(attachment[key])
        normalized.equal?(attachment[key]) ? attachment : attachment.merge(key => normalized)
      end

      def content_key(attachment)
        return :content if attachment.key?(:content)
        return "content" if attachment.key?("content")

        nil
      end

      def normalize_content(content)
        if byte_array?(content)
          Base64.strict_encode64(content.pack("C*"))
        elsif content.is_a?(String) && content.match?(/[\r\n]/) && content.match?(BASE64_MULTILINE_PATTERN)
          content.delete("\r\n")
        else
          content
        end
      end

      def byte_array?(value)
        value.is_a?(Array) && value.all? { |byte| byte.is_a?(Integer) && byte.between?(0, 255) }
      end
    end
  end
end

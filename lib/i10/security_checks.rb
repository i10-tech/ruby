# frozen_string_literal: true

module I10
  # security checks api wrapper
  module SecurityChecks
    class << self
      # https://docs.i10.tech/api-reference/security-checks/list-security-checks
      def list
        I10::Request.new("security-checks", {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/security-checks/retrieve-security-check
      def get(security_check_id)
        if security_check_id.nil? || security_check_id.empty?
          raise ArgumentError, "Missing required `security_check_id` field"
        end

        I10::Request.new("security-checks/#{ERB::Util.url_encode(security_check_id)}", {}, "get").perform
      end

      # Retrieve the API keys, apps, or client versions that a security check flags.
      # Up to 250 findings. `finding_count` on the check is the full number.
      #
      # https://docs.i10.tech/api-reference/security-checks/list-security-check-findings
      def list_findings(security_check_id)
        if security_check_id.nil? || security_check_id.empty?
          raise ArgumentError, "Missing required `security_check_id` field"
        end

        path = "security-checks/#{ERB::Util.url_encode(security_check_id)}/findings"
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/security-checks/run-security-checks
      def recheck
        I10::Request.new("security-checks/recheck", {}, "post").perform
      end
    end
  end
end

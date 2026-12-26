# frozen_string_literal: true

module I10
  module Automations
    # Automation Runs api wrapper
    module Runs
      class << self
        # https://docs.i10.tech/api-reference/automations/list-automation-runs
        def list(automation_id, params = {})
          base_path = "automations/#{automation_id}/runs"
          query = (params || {}).transform_values { |value| value.is_a?(Array) ? value.join(",") : value }
          path = I10::PaginationHelper.build_paginated_path(base_path, query)
          I10::Request.new(path, {}, "get").perform
        end

        # https://docs.i10.tech/api-reference/automations/get-automation-run
        def get(automation_id, run_id)
          I10::Request.new("automations/#{automation_id}/runs/#{run_id}", {}, "get").perform
        end

        # https://docs.i10.tech/api-reference/automations/cancel-automation-run
        def cancel(automation_id, run_id)
          I10::Request.new("automations/#{automation_id}/runs/#{run_id}/cancel", {}, "post").perform
        end

        # https://docs.i10.tech/api-reference/automations/retry-automation-run
        def retry(automation_id, run_id)
          I10::Request.new("automations/#{automation_id}/runs/#{run_id}/retry", {}, "post").perform
        end
      end
    end
  end
end

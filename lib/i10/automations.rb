# frozen_string_literal: true

module I10
  # automations api wrapper
  module Automations
    class << self
      # https://docs.i10.tech/api-reference/automations/create-automation
      def create(params = {})
        I10::Request.new("automations", params, "post").perform
      end

      # https://docs.i10.tech/api-reference/automations/get-automation
      def get(automation_id = "")
        I10::Request.new("automations/#{automation_id}", {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/automations/update-automation
      def update(params = {})
        path = "automations/#{params[:automation_id]}"
        payload = params.reject { |k, _| k == :automation_id }
        I10::Request.new(path, payload, "patch").perform
      end

      # https://docs.i10.tech/api-reference/automations/delete-automation
      def remove(automation_id = "")
        I10::Request.new("automations/#{automation_id}", {}, "delete").perform
      end

      # https://docs.i10.tech/api-reference/automations/duplicate-automation
      def duplicate(automation_id = "")
        I10::Request.new("automations/#{automation_id}/duplicate", {}, "post").perform
      end

      # https://docs.i10.tech/api-reference/automations/stop-automation
      def stop(automation_id = "", params = {})
        I10::Request.new("automations/#{automation_id}/stop", params.slice(:drain), "post").perform
      end

      # https://docs.i10.tech/api-reference/automations/list-automations
      def list(params = {})
        path = I10::PaginationHelper.build_paginated_path("automations", params)
        I10::Request.new(path, {}, "get").perform
      end
    end
  end
end

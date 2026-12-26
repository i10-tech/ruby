# frozen_string_literal: true

module I10
  # Templates api wrapper
  module Templates
    class << self
      # https://docs.i10.tech/api-reference/templates/create-template
      def create(params = {})
        path = "templates"
        I10::Request.new(path, params, "post").perform
      end

      # https://docs.i10.tech/api-reference/templates/get-template
      def get(template_id = "")
        path = "templates/#{template_id}"
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/templates/update-template
      def update(template_id, params = {})
        path = "templates/#{template_id}"
        I10::Request.new(path, params, "patch").perform
      end

      # https://docs.i10.tech/api-reference/templates/publish-template
      def publish(template_id = "")
        path = "templates/#{template_id}/publish"
        I10::Request.new(path, {}, "post").perform
      end

      # https://docs.i10.tech/api-reference/templates/duplicate-template
      def duplicate(template_id = "")
        path = "templates/#{template_id}/duplicate"
        I10::Request.new(path, {}, "post").perform
      end

      # https://docs.i10.tech/api-reference/templates/list-templates
      def list(params = {})
        path = I10::PaginationHelper.build_paginated_path("templates", params)
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/templates/delete-template
      def remove(template_id = "")
        path = "templates/#{template_id}"
        I10::Request.new(path, {}, "delete").perform
      end
    end
  end
end

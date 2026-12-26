# frozen_string_literal: true

module I10
  # api keys api wrapper
  module ApiKeys
    class << self
      # https://docs.i10.tech/api-reference/api-keys/create-api-key
      def create(params)
        path = "api-keys"
        I10::Request.new(path, params, "post").perform
      end

      # https://docs.i10.tech/api-reference/api-keys/list-api-keys
      def list(params = {})
        path = I10::PaginationHelper.build_paginated_path("api-keys", params)
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/api-keys/delete-api-key
      def remove(api_key_id = "")
        path = "api-keys/#{api_key_id}"
        I10::Request.new(path, {}, "delete").perform
      end

      # https://docs.i10.tech/api-reference/api-keys/update-api-key
      def update(params)
        path = "api-keys/#{params[:id]}"
        I10::Request.new(path, { name: params[:name] }, "patch").perform
      end
    end
  end
end

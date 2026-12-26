# frozen_string_literal: true

module I10
  # Segments api wrapper
  module Segments
    class << self
      # https://docs.i10.tech/api-reference/segments/create-segment
      def create(params)
        path = "segments"
        I10::Request.new(path, params, "post").perform
      end

      # https://docs.i10.tech/api-reference/segments/get-segment
      def get(segment_id = "")
        path = "segments/#{segment_id}"
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/segments/update-segment
      def update(params = {})
        path = "segments/#{params[:segment_id]}"
        I10::Request.new(path, { name: params[:name] }, "patch").perform
      end

      # https://docs.i10.tech/api-reference/segments/list-segments
      def list(params = {})
        path = I10::PaginationHelper.build_paginated_path("segments", params)
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/segments/delete-segment
      def remove(segment_id = "")
        path = "segments/#{segment_id}"
        I10::Request.new(path, {}, "delete").perform
      end
    end
  end
end

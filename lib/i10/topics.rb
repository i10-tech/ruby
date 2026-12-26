# frozen_string_literal: true

module I10
  # Topics api wrapper
  module Topics
    class << self
      # https://docs.i10.tech/api-reference/topics/create-topic
      def create(params = {})
        path = "topics"
        I10::Request.new(path, params, "post").perform
      end

      # https://docs.i10.tech/api-reference/topics/get-topic
      def get(topic_id = "")
        path = "topics/#{topic_id}"
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/topics/update-topic
      def update(params = {})
        path = "topics/#{params[:topic_id]}"
        I10::Request.new(path, params.except(:topic_id), "patch").perform
      end

      # https://docs.i10.tech/api-reference/topics/list-topics
      def list(params = {})
        path = I10::PaginationHelper.build_paginated_path("topics", params)
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/topics/delete-topic
      def remove(topic_id = "")
        path = "topics/#{topic_id}"
        I10::Request.new(path, {}, "delete").perform
      end
    end
  end
end

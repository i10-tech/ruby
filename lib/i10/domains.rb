# frozen_string_literal: true

module I10
  # domains api wrapper
  module Domains
    class << self
      # https://docs.i10.tech/api-reference/domains/create-domain
      def create(params)
        path = "domains"
        I10::Request.new(path, params, "post").perform
      end

      # https://docs.i10.tech/api-reference/domains/update-domain
      def update(params)
        path = "domains/#{params[:id]}"
        I10::Request.new(path, params.except(:id), "patch").perform
      end

      # https://docs.i10.tech/api-reference/domains/get-domain
      def get(domain_id = "")
        path = "domains/#{domain_id}"
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/domains/list-domains
      def list(params = {})
        path = I10::PaginationHelper.build_paginated_path("domains", params)
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/domains/delete-domain
      def remove(domain_id = "")
        path = "domains/#{domain_id}"
        I10::Request.new(path, {}, "delete").perform
      end

      # https://docs.i10.tech/api-reference/domains/get-domain-connect-link
      def get_connect_link(domain_id = "")
        path = "domains/#{domain_id}/connect-link"
        I10::Request.new(path, {}, "get").perform
      end

      # Triggers domain verification. Pass `scope: ["forge"]` to re-check only
      # the Forge record; without a scope the whole domain is verified.
      #
      # https://docs.i10.tech/api-reference/domains/verify-domain
      def verify(domain_id = "", params = {})
        path = "domains/#{domain_id}/verify"
        I10::Request.new(path, params.slice(:scope), "post").perform
      end
    end
  end
end

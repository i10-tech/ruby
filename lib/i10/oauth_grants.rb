# frozen_string_literal: true

module I10
  # oauth grants api wrapper
  module OAuthGrants
    class << self
      # https://docs.i10.tech/api-reference/oauth/list-grants
      def list(params = {})
        path = I10::PaginationHelper.build_paginated_path("oauth/grants", params)
        I10::Request.new(path, {}, "get").perform
      end

      # https://docs.i10.tech/api-reference/oauth/revoke-grant
      def revoke(oauth_grant_id = "")
        path = "oauth/grants/#{oauth_grant_id}"
        I10::Request.new(path, {}, "delete").perform
      end
    end
  end
end

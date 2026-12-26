# frozen_string_literal: true

module I10
  module Domains
    # Domain Forge API wrapper
    module Forge
      class << self
        #
        # Activate Forge on a domain. Returns the full domain, in the same shape
        # as I10::Domains.get. Enabling a domain that is already migrated is
        # idempotent and returns its current state.
        #
        # @param params [Hash] the parameters
        # @option params [String] :id the ID of the domain (required)
        # @option params [String] :custom_return_path subdomain for the Return-Path address,
        #   validated like :custom_return_path on I10::Domains.create. When omitted, the
        #   server picks a free DNS label. Set once: it cannot be changed afterwards.
        #
        # https://docs.i10.tech/api-reference/domains/enable-forge
        def enable(params)
          path = "domains/#{params[:id]}/forge"
          I10::Request.new(path, params.slice(:custom_return_path), "post").perform
        end
      end
    end
  end
end

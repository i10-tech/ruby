# frozen_string_literal: true

module I10
  # Contacts api wrapper
  module Contacts
    class << self
      # https://docs.i10.tech/api-reference/contacts/create-contact
      def create(params)
        if params[:audience_id]
          path = "audiences/#{params[:audience_id]}/contacts"
          # Audience-scoped contacts don't support properties
          payload = params.reject { |key, _| key == :properties }
        else
          path = "contacts"
          payload = params
        end
        I10::Request.new(path, payload, "post").perform
      end

      #
      # Retrieves a contact
      #
      # @param params [Hash] the parameters
      # @option params [String] :id either the contact id or contact's email (required)
      # @option params [String] :audience_id optional audience id to scope the operation
      #
      # @example Get contact by ID
      #   I10::Contacts.get(id: "contact_123")
      #
      # @example Get contact scoped to an audience
      #   I10::Contacts.get(id: "contact_123", audience_id: "aud_456")
      #
      # https://docs.i10.tech/api-reference/contacts/get-contact
      def get(params = {})
        raise ArgumentError, "Missing `id` or `email` field" if params[:id].nil? && params[:email].nil?

        audience_id = params[:audience_id]
        contact_id = params[:id] || params[:email]
        path = if audience_id
                 "audiences/#{audience_id}/contacts/#{ERB::Util.url_encode(contact_id)}"
               else
                 "contacts/#{ERB::Util.url_encode(contact_id)}"
               end
        I10::Request.new(path, {}, "get").perform
      end

      #
      # List contacts
      #
      # @param params [Hash] optional parameters including pagination
      # @option params [String] :audience_id optional audience id to scope the operation
      # @option params [Integer] :limit number of records to return
      # @option params [String] :cursor pagination cursor
      #
      # @example List all contacts
      #   I10::Contacts.list
      #
      # @example List contacts with pagination
      #   I10::Contacts.list(limit: 10)
      #
      # @example List contacts scoped to a segment
      #   I10::Contacts.list(segment_id: "seg_456", limit: 10)
      #
      # @example List contacts scoped to an audience
      #   I10::Contacts.list(audience_id: "aud_456", limit: 10)
      #
      # https://docs.i10.tech/api-reference/contacts/list-contacts
      def list(params = {})
        path = if params[:audience_id]
                 audience_id = params[:audience_id]
                 I10::PaginationHelper.build_paginated_path("audiences/#{audience_id}/contacts",
                                                            params.except(:audience_id))
               elsif params[:segment_id]
                 segment_id = params[:segment_id]
                 I10::PaginationHelper.build_paginated_path("segments/#{segment_id}/contacts",
                                                            params.except(:segment_id))
               else
                 I10::PaginationHelper.build_paginated_path("contacts", params)
               end
        I10::Request.new(path, {}, "get").perform
      end

      #
      # Remove a contact
      #
      # @param params [Hash] the parameters
      # @option params [String] :id either the contact id or contact email (required)
      # @option params [String] :audience_id optional audience id to scope the operation
      #
      # @example Remove contact by ID
      #   I10::Contacts.remove(id: "contact_123")
      #
      # @example Remove contact scoped to an audience
      #   I10::Contacts.remove(id: "contact_123", audience_id: "aud_456")
      #
      # https://docs.i10.tech/api-reference/contacts/delete-contact
      def remove(params = {})
        raise ArgumentError, "Missing `id` or `email` field" if params[:id].nil? && params[:email].nil?

        audience_id = params[:audience_id]
        contact_id = params[:id] || params[:email]
        path = if audience_id
                 "audiences/#{audience_id}/contacts/#{ERB::Util.url_encode(contact_id)}"
               else
                 "contacts/#{ERB::Util.url_encode(contact_id)}"
               end
        I10::Request.new(path, {}, "delete").perform
      end

      #
      # Update a contact
      #
      # @param params [Hash] the contact params
      # https://docs.i10.tech/api-reference/contacts/update-contact
      def update(params)
        raise ArgumentError, "Missing `id` or `email` field" if params[:id].nil? && params[:email].nil?

        contact_id = params[:id] || params[:email]
        if params[:audience_id]
          path = "audiences/#{params[:audience_id]}/contacts/#{ERB::Util.url_encode(contact_id)}"
          # Audience-scoped contacts don't support properties
          payload = params.except(:id, :audience_id, :properties)
        else
          path = "contacts/#{ERB::Util.url_encode(contact_id)}"
          payload = params.except(:id)
        end
        I10::Request.new(path, payload, "patch").perform
      end
    end
  end
end

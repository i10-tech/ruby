# frozen_string_literal: true

# Version
require "i10/version"

# Utils
require "httparty"
require "json"
require "cgi"
require "erb"
require "i10/errors"
require "i10/response"
require "i10/client"
require "i10/request"
require "i10/multipart_request"
require "i10/pagination_helper"
require "i10/attachment_normalizer"

# API Operations
require "i10/segments"
require "i10/api_keys"
require "i10/broadcasts"
require "i10/batch"
require "i10/contacts"
require "i10/contacts/imports"
require "i10/contacts/segments"
require "i10/contacts/topics"
require "i10/contact_properties"
require "i10/domains"
require "i10/domains/claims"
require "i10/domains/forge"
require "i10/emails"
require "i10/templates"
require "i10/emails/receiving"
require "i10/emails/attachments"
require "i10/emails/receiving/attachments"
require "i10/logs"
require "i10/topics"
require "i10/webhooks"
require "i10/oauth_grants"
require "i10/security_checks"
require "i10/automations"
require "i10/automations/runs"
require "i10/events"
require "i10/suppressions"
require "i10/suppressions/batch"
require "i10/usage"
require "i10/inboxes"
require "i10/inboxes/agent"
require "i10/inboxes/labels"
require "i10/inboxes/threads"
require "i10/inboxes/threads/emails"
require "i10/inboxes/threads/labels"
require "i10/inboxes/drafts"

# Rails
require "i10/railtie" if defined?(Rails) && defined?(ActionMailer)
require "i10/action_mailbox" if defined?(Rails) && defined?(ActionMailbox)

# Main I10 module
module I10
  class << self
    attr_writer :api_key

    def api_key
      return @api_key if defined?(@api_key)

      ENV["I10_API_KEY"]
    end

    def configure
      yield self if block_given?
      true
    end
    alias config configure
  end

  # @deprecated Use Segments instead
  Audiences = Segments
end

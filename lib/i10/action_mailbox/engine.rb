# frozen_string_literal: true

require "rails/engine"

module I10
  module ActionMailbox
    # Rails engine that routes I10's +email.received+ webhooks to the
    # Action Mailbox ingress controller.
    class Engine < ::Rails::Engine
      initializer "i10.action_mailbox.routes" do |app|
        app.routes.append do
          post "/rails/action_mailbox/i10/inbound_emails",
               to: "action_mailbox/ingresses/i10/inbound_emails#create",
               as: :rails_i10_inbound_emails
        end
      end
    end
  end
end

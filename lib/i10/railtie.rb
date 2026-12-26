# frozen_string_literal: true

require "i10"
require "i10/mailer"

module I10
  # Main railtime class
  class Railtie < ::Rails::Railtie
    ActiveSupport.on_load(:action_mailer) do
      add_delivery_method :i10, I10::Mailer
      ActiveSupport.run_load_hooks(:i10_mailer, I10::Mailer)
    end
  end
end

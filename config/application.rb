require_relative "boot"

require "rails"
# Only the frameworks this application uses (no mailer, storage, cable, jobs).
require "active_model/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"
require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Gradebook
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.0

    config.time_zone = "Europe/Tirane"

    # Generators should produce HAML views and no helpers/assets noise.
    config.generators do |g|
      g.template_engine :haml
      g.helper false
      g.assets false
    end
  end
end

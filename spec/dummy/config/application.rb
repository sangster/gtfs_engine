# frozen_string_literal: true

require 'rails'
require 'active_record/railtie'
require 'action_controller/railtie'

require 'gtfs_engine'

module Dummy
  # A minimal application which mounts the engine, for the specs.
  class Application < Rails::Application
    config.root = File.expand_path('..', __dir__)
    config.load_defaults Rails::VERSION::STRING.to_f
    config.eager_load = false
    config.api_only = true
    config.cache_classes = true
    config.active_support.deprecation = :raise
    config.action_dispatch.show_exceptions = :none
    config.secret_key_base = 'dummy'
    config.logger = Logger.new(nil)
  end
end

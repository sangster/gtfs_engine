# frozen_string_literal: true

module GtfsEngine
  # Mounts the engine's JSON:API in a Rails application.
  #
  # @example config/routes.rb
  #   mount GtfsEngine::Engine, at: '/gtfs'
  class Engine < ::Rails::Engine
    isolate_namespace GtfsEngine
    engine_name 'gtfs_engine'

    config.generators do |generators|
      generators.test_framework :rspec
    end
  end
end

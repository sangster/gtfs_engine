# frozen_string_literal: true

require 'gtfs_reader'

require_relative 'gtfs_engine/version'
require_relative 'gtfs_engine/engine'
require_relative 'gtfs_engine/configuration'
require_relative 'gtfs_engine/importer'
require_relative 'gtfs_engine/json_api'

# A Rails engine which imports GTFS feeds into your application's database, and
# serves them through a read-only JSON:API.
#
# @example config/initializers/gtfs_engine.rb
#   GtfsEngine.configure do |config|
#     config.source(:halifax) do |source|
#       source.url = 'https://example.com/halifax/google_transit.zip'
#     end
#   end
#
# @example Importing a feed
#   GtfsEngine.update(:halifax) # or: bin/rails gtfs_engine:update[halifax]
module GtfsEngine
  class << self
    # @return [Configuration] the engine's configuration
    def config
      @config ||= Configuration.new
    end

    # Configure the engine.
    #
    # @yieldparam config [Configuration] the engine's configuration
    # @return [Configuration] the engine's configuration
    def configure
      yield config if block_given?
      config
    end

    # Discard the engine's configuration, replacing it with a new one which uses
    # the default GtfsReader configuration.
    #
    # @return [void]
    def reset_config!
      @config = nil
    end

    # Import a source. See {Configuration#update}.
    #
    # @param name [Symbol] the name of the source
    # @return [void]
    delegate :update, to: :config

    # Import every source. See {Configuration#update_all}.
    #
    # @return [void]
    delegate :update_all, to: :config
  end
end

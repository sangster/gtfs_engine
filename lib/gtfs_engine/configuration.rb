# frozen_string_literal: true

module GtfsEngine
  # The GTFS feeds to import, and how to import them.
  #
  # Sources are {https://rubydoc.info/gems/gtfs_reader GtfsReader} sources,
  # defined in a GtfsReader configuration, with handlers which import their
  # files into the engine's tables.
  #
  # @example config/initializers/gtfs_engine.rb
  #   GtfsEngine.configure do |config|
  #     config.source(:halifax) do |source|
  #       source.title = 'Halifax Transit'
  #       source.url = 'https://example.com/halifax/google_transit.zip'
  #     end
  #   end
  class Configuration
    # The default number of rows inserted at a time.
    DEFAULT_BATCH_SIZE = 1_000

    # The default number of seconds API responses may be cached for.
    DEFAULT_CACHE_MAX_AGE = 3600

    # @return [GtfsReader::Configuration] the GtfsReader configuration the
    #   sources are defined in
    attr_reader :reader

    # @return [Integer] the most rows inserted at a time. Only affects sources
    #   defined after it is set.
    attr_accessor :batch_size

    # @return [Integer] the number of seconds clients and proxies may cache
    #   API responses for
    attr_accessor :cache_max_age

    # @param reader [GtfsReader::Configuration] the GtfsReader configuration
    #   to define sources in
    def initialize(reader: GtfsReader.config)
      @reader = reader
      @batch_size = DEFAULT_BATCH_SIZE
      @cache_max_age = DEFAULT_CACHE_MAX_AGE
      @importers = {}
    end

    # Define a source to import, or change an existing one.
    #
    # The engine sets the source's +before+ callback, and a handler for each
    # file it has a table for. You can define handlers for other files, or
    # replace the engine's.
    #
    # @param name [Symbol] the name of the source
    # @yieldparam source [GtfsReader::Config::Source] the source, to
    #   configure
    # @return [GtfsReader::Config::Source] the source
    def source(name)
      reader.source(name) do |source|
        @importers[name] ||= Importer.new(source, batch_size:).tap(&:install)
        yield source if block_given?
      end
    end

    # @return [Array<Symbol>] the names of the sources defined with {#source}
    def source_names
      @importers.keys
    end

    # Import the current version of a source's feed, unless it has already
    # been imported.
    #
    # The import is done in a transaction, so if it fails, none of it is
    # kept.
    #
    # @param name [Symbol] the name of the source
    # @return [void]
    # @raise [GtfsReader::UnknownSourceError] if no source has the given name
    # @raise [GtfsReader::GtfsError] if the feed can't be read
    def update(name)
      DataSet.transaction { reader.update(name) }
    end

    # Import every source defined with {#source}.
    #
    # @return [void]
    # @raise (see #update)
    def update_all
      source_names.each { |name| update(name) }
    end
  end
end

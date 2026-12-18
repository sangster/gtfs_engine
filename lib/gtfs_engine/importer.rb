# frozen_string_literal: true

module GtfsEngine
  # Imports a source's feed into the engine's tables, as a new {DataSet}.
  #
  # Values are inserted in batches, with +insert_all!+, so models' validations
  # and callbacks aren't run. Each value is cast to its column's type, and
  # columns in the feed which the table lacks are ignored, so the feed may use
  # any part of the GTFS reference.
  class Importer
    # @return [GtfsReader::Config::Source] the source to import
    attr_reader :source

    # @return [DataSet, nil] the data set being imported, once the import has
    #   started
    attr_reader :data_set

    # @param source [GtfsReader::Config::Source] the source to import
    # @param batch_size [Integer] the most rows to insert at a time
    def initialize(source, batch_size: Configuration::DEFAULT_BATCH_SIZE)
      @source = source
      @batch_size = batch_size
    end

    # Set the source's +before+ callback, and its handlers for each file in
    # {DataSet::FILES}.
    #
    # @return [self]
    def install
      source.before { |identifier| start(identifier) }

      DataSet::FILES.each do |file, association|
        source.on_batch(file, size: @batch_size, parse: false) do |batch|
          import(association, batch)
        end
      end
      self
    end

    # Start importing a version of the feed, creating its {DataSet}.
    #
    # @param identifier [String] identifies the version of the feed, like its
    #   ETag
    # @return [DataSet] the new data set
    # @raise [GtfsReader::SkipSourceError] if this version of the feed has
    #   already been imported
    def start(identifier)
      name = source.name.to_s
      etag = public_identifier(identifier)
      raise GtfsReader::SkipSourceError, "#{name} #{etag} has already been imported" if DataSet.exists?(name:, etag:)

      @data_set = DataSet.create!(name:, title: source.title.presence || name.titleize,
                                  url: public_location, etag:)
    end

    # Insert a batch of rows from a file.
    #
    # @param association [Symbol] the {DataSet} association of the file's
    #   model, like +:stops+
    # @param batch [GtfsReader::Batch] the rows, as raw values
    # @return [void]
    # @raise [RuntimeError] if the import hasn't been started with {#start}
    def import(association, batch)
      raise "#{source.name}: import not started" unless data_set

      model = DataSet.reflect_on_association(association).klass
      model.insert_all!(records(model, batch)) # rubocop:disable Rails/SkipsModelValidations
    end

    private

    # The URL of a remote feed, or the filename of a local one. Data sets are
    # served by the API, which shouldn't reveal the server's directories.
    def public_location
      source.url || File.basename(source.path)
    end

    # GtfsReader identifies a local feed by its path and modification time.
    def public_identifier(identifier)
      source.path ? identifier.delete_prefix("#{File.dirname(source.path)}/") : identifier
    end

    # @return [Array<Hash>] the batch's rows, as attributes of the model, with
    #   only the columns the model has
    def records(model, batch)
      columns = batch.columns.each_with_index.select { |column, _| model.has_attribute?(column) }
      types = columns.to_h { |column, _| [column, model.type_for_attribute(column)] }

      batch.rows.map do |row|
        columns.each_with_object({ data_set_id: data_set.id }) do |(column, index), record|
          record[column] = types[column].cast(row[index])
        end
      end
    end
  end
end

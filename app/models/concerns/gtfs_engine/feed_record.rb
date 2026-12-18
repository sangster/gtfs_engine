# frozen_string_literal: true

module GtfsEngine
  # A record imported from a file in a GTFS feed, which belongs to the {DataSet}
  # it was imported in.
  #
  # GTFS identifiers, like +stop_id+, are only unique within a feed, so
  # associations between records match on the +data_set_id+ as well as the GTFS
  # identifier. Use {ClassMethods#belongs_to_feed} and
  # {ClassMethods#has_many_in_feed} to define them.
  module FeedRecord
    extend ActiveSupport::Concern

    included do
      belongs_to :data_set
    end

    # Defines associations between records in the same feed.
    module ClassMethods
      # Define a +belongs_to+ association to a record in the same feed.
      #
      # @param name [Symbol] the name of the association
      # @param foreign_key [Symbol] this record's column holding the GTFS
      #   identifier of the associated record
      # @param primary_key [Symbol] the associated record's GTFS identifier
      #   column. Defaults to +foreign_key+.
      # @param options [Hash] other options for +belongs_to+
      # @return [void]
      def belongs_to_feed(name, foreign_key:, primary_key: foreign_key, **options)
        belongs_to(name, foreign_key: [:data_set_id, foreign_key], primary_key: [:data_set_id, primary_key],
                         optional: true, **options)
      end

      # Define a +has_many+ association to records in the same feed.
      #
      # @param name [Symbol] the name of the association
      # @param foreign_key [Symbol] the associated records' column holding the
      #   GTFS identifier of this record
      # @param primary_key [Symbol] this record's GTFS identifier column.
      #   Defaults to +foreign_key+.
      # @param options [Hash] other options for +has_many+
      # @return [void]
      def has_many_in_feed(name, foreign_key:, primary_key: foreign_key, **options) # rubocop:disable Naming/PredicatePrefix
        # The records are deleted along with their data set, not with each other.
        has_many(name, foreign_key: [:data_set_id, foreign_key], primary_key: [:data_set_id, primary_key], **options) # rubocop:disable Rails/HasManyOrHasOneDependent
      end
    end
  end
end

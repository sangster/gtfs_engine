# frozen_string_literal: true

module GtfsEngine
  module JsonApi
    # Describes how a model is presented as a JSON:API resource.
    #
    # A resource whose records have a GTFS identifier, like a stop's
    # +stop_id+, is identified by it. Others are identified by their database
    # ID.
    class Resource
      # @return [String] the resource's type, like +"stops"+
      attr_reader :type

      # @return [Symbol] the column identifying each record
      attr_reader :id_column

      # @return [Hash{String => Relationship}] the resource's relationships, by
      #   name
      attr_reader :relationships

      # @return [Hash{String => Proc}] filters other than the resource's
      #   attributes, by name. Each is called with the scope to filter and the
      #   filter's value, and returns the filtered scope.
      attr_reader :filters

      # @return [Array<Resource>] the resources for the engine's models
      def self.defaults # rubocop:disable Metrics/MethodLength, Metrics/AbcSize
        [
          new('agencies', 'GtfsEngine::Agency'),
          new('stops', 'GtfsEngine::Stop', id_column: :stop_id, relationships: [
                Relationship.new('parent', 'stops', :parent_station)
              ]),
          new('routes', 'GtfsEngine::Route', id_column: :route_id),
          new('trips', 'GtfsEngine::Trip', id_column: :trip_id, relationships: [
                Relationship.new('route', 'routes', :route_id),
                Relationship.new('calendar', 'calendars', :service_id)
              ]),
          new('stop_times', 'GtfsEngine::StopTime', relationships: [
                Relationship.new('trip', 'trips', :trip_id),
                Relationship.new('stop', 'stops', :stop_id)
              ]),
          new('calendars', 'GtfsEngine::Calendar', id_column: :service_id, filters: {
                'date' => ->(scope, value) { scope.active_on(Query.parse_date(value, 'filter[date]')) }
              }),
          new('calendar_dates', 'GtfsEngine::CalendarDate', relationships: [
                Relationship.new('calendar', 'calendars', :service_id)
              ]),
          new('fare_attributes', 'GtfsEngine::FareAttribute', id_column: :fare_id),
          new('fare_rules', 'GtfsEngine::FareRule', relationships: [
                Relationship.new('fare_attribute', 'fare_attributes', :fare_id),
                Relationship.new('route', 'routes', :route_id)
              ]),
          new('shapes', 'GtfsEngine::Shape'),
          new('frequencies', 'GtfsEngine::Frequency', relationships: [
                Relationship.new('trip', 'trips', :trip_id)
              ]),
          new('transfers', 'GtfsEngine::Transfer', relationships: [
                Relationship.new('from_stop', 'stops', :from_stop_id),
                Relationship.new('to_stop', 'stops', :to_stop_id)
              ]),
          new('feed_infos', 'GtfsEngine::FeedInfo')
        ]
      end

      # @param type [String] the resource's type
      # @param model_name [String] the name of the resource's model class
      # @param id_column [Symbol] the column identifying each record
      # @param relationships [Array<Relationship>] the resource's relationships
      # @param filters [Hash{String => Proc}] filters other than the
      #   resource's attributes. See {#filters}.
      def initialize(type, model_name, id_column: :id, relationships: [], filters: {})
        @type = type
        @model_name = model_name
        @id_column = id_column
        @relationships = relationships.index_by(&:name).freeze
        @filters = filters.freeze
      end

      # @return [Class<ActiveRecord::Base>] the resource's model. It's looked
      #   up each time, so it works with code reloading.
      def model
        @model_name.constantize
      end

      # @return [Array<Symbol>] the names of the resource's attributes: its
      #   model's columns, except its database and data set IDs
      def attributes
        model.column_names.map(&:to_sym) - %i[id data_set_id]
      end

      # @return [Array<String>] the names of the attributes and relationships
      #   which may be listed in a +fields+ parameter
      def field_names
        attributes.map(&:to_s) + relationships.keys
      end

      # @param data_set [DataSet]
      # @return [ActiveRecord::Relation] the resource's records in the data set
      def scope(data_set)
        model.where(data_set_id: data_set.id)
      end

      # @param data_set [DataSet]
      # @param id [String] a resource ID
      # @return [ActiveRecord::Base] the record with the ID
      # @raise [ActiveRecord::RecordNotFound] if there is no such record
      def find(data_set, id)
        scope(data_set).find_by!(id_column => id)
      end

      # @param record [ActiveRecord::Base]
      # @return [String] the record's resource ID
      def id_of(record)
        record[id_column].to_s
      end
    end
  end
end

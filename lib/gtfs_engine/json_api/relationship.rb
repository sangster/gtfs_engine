# frozen_string_literal: true

module GtfsEngine
  module JsonApi
    # A to-one relationship between resources, through a GTFS identifier: a
    # trip's route is the route whose +route_id+ is the trip's +route_id+.
    #
    # @!attribute [r] name
    #   @return [String] the relationship's name, like +"route"+
    # @!attribute [r] type
    #   @return [String] the related resource's type, like +"routes"+
    # @!attribute [r] foreign_key
    #   @return [Symbol] the column holding the related resource's ID, like
    #     +:route_id+
    Relationship = Data.define(:name, :type, :foreign_key) do
      # @return [Resource] the related resource
      def resource
        JsonApi.resource(type)
      end

      # @param record [ActiveRecord::Base]
      # @return [String, nil] the related resource's ID, if the record has one
      def related_id(record)
        record[foreign_key].presence&.to_s
      end
    end
  end
end

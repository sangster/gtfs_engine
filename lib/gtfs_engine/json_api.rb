# frozen_string_literal: true

require_relative 'json_api/error'
require_relative 'json_api/relationship'
require_relative 'json_api/resource'
require_relative 'json_api/query'
require_relative 'json_api/document'

module GtfsEngine
  # Presents the engine's records as a {https://jsonapi.org/format/ JSON:API}.
  module JsonApi
    # The media type of JSON:API documents.
    MEDIA_TYPE = 'application/vnd.api+json'

    # @return [Hash{String => Resource}] the resource types served by the API,
    #   by type
    def self.resources
      @resources ||= Resource.defaults.index_by(&:type).freeze
    end

    # @param type [String] a resource type, like +"stops"+
    # @return [Resource] the resource
    # @raise [KeyError] if there is no such resource type
    def self.resource(type)
      resources.fetch(type.to_s)
    end
  end
end

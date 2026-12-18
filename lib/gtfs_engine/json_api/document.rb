# frozen_string_literal: true

module GtfsEngine
  module JsonApi
    # Builds a JSON:API document of a data set's records.
    class Document
      # @param resource [Resource] the resource of the primary data
      # @param data_set [DataSet] the data set the records are in
      # @param query [Query] the request's query parameters
      # @param base_url [String] the URL of the data set, under which each
      #   resource's URL is formed
      def initialize(resource:, data_set:, query:, base_url:)
        @resource = resource
        @data_set = data_set
        @query = query
        @base_url = base_url
      end

      # @param records [Array<ActiveRecord::Base>] the primary data
      # @param links [Hash] the document's top-level links
      # @return [Hash] a document of a collection of resources
      def collection(records, links: {})
        document(records.map { |record| resource_object(@resource, record) }, records, links)
      end

      # @param record [ActiveRecord::Base] the primary data
      # @return [Hash] a document of a single resource
      def single(record)
        document(resource_object(@resource, record), [record], { self: resource_url(@resource, record) })
      end

      # @param resource [Resource]
      # @param record [ActiveRecord::Base]
      # @return [String] the resource's URL
      def resource_url(resource, record)
        url_for(resource.type, resource.id_of(record))
      end

      private

      def document(data, records, links)
        included = included_objects(records)
        { data:, included: (included unless @query.includes.empty?), links: }.compact
      end

      def url_for(type, id)
        "#{@base_url}/#{type}/#{ERB::Util.url_encode(id)}"
      end

      def resource_object(resource, record)
        fields = @query.fields(resource.type)
        {
          type: resource.type,
          id: resource.id_of(record),
          attributes: attributes(resource, record, fields),
          relationships: relationships(resource, record, fields).presence,
          links: { self: resource_url(resource, record) }
        }.compact
      end

      def attributes(resource, record, fields)
        names = resource.attributes
        names = names.select { |name| fields.include?(name.to_s) } if fields
        names.index_with { |name| record[name] }
      end

      def relationships(resource, record, fields)
        resource.relationships.filter_map do |name, relationship|
          next if fields&.exclude?(name)

          id = relationship.related_id(record)
          object = if id
                     { data: { type: relationship.type, id: },
                       links: { related: url_for(relationship.type, id) } }
                   else
                     { data: nil }
                   end
          [name, object]
        end.to_h
      end

      # The related resources asked for with +include+, without repeating
      # those already in the document.
      def included_objects(records)
        seen = records.to_set { |record| [@resource.type, @resource.id_of(record)] }

        @query.includes.flat_map do |relationship|
          ids = records.filter_map { |record| relationship.related_id(record) }.uniq
          related = relationship.resource
          related.scope(@data_set).where(related.id_column => ids).filter_map do |record|
            resource_object(related, record) if seen.add?([related.type, related.id_of(record)])
          end
        end
      end
    end
  end
end

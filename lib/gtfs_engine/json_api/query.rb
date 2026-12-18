# frozen_string_literal: true

module GtfsEngine
  module JsonApi
    # The JSON:API query parameters of a request: +filter+, +page+, +fields+,
    # and +include+.
    #
    # Sorting isn't supported; records are always in the order they were
    # imported.
    class Query
      # The number of records in a page, unless +page[size]+ is given.
      DEFAULT_PAGE_SIZE = 100

      # The most records +page[size]+ may ask for.
      MAX_PAGE_SIZE = 1_000

      # @return [Integer] the number of records in a page
      attr_reader :page_size

      # @return [Integer, nil] the database ID of the record before this page
      attr_reader :after

      # @param value [String] a date, as +YYYY-MM-DD+
      # @param parameter [String] the name of the parameter giving the date
      # @return [Date]
      # @raise [Error] if the value isn't a date
      def self.parse_date(value, parameter)
        Date.iso8601(value.to_s)
      rescue Date::Error
        raise Error.new("#{value.inspect} is not a date, like 2026-12-31", parameter:)
      end

      # @param resource [Resource] the resource being requested
      # @param params [Hash, ActionController::Parameters] the query
      #   parameters
      # @raise [Error] if a parameter is invalid
      def initialize(resource, params)
        @resource = resource
        @params = params.respond_to?(:to_unsafe_h) ? params.to_unsafe_h : params.to_h
        @params = @params.with_indifferent_access

        check_parameters
        @page_size, @after = parse_page
        @fields = parse_fields
        @includes = parse_includes
      end

      # @param scope [ActiveRecord::Relation] the resource's records
      # @return [ActiveRecord::Relation] the records matching the +filter+
      #   parameters. A comma-separated value matches any of its values, and
      #   an empty value matches records without one.
      # @raise [Error] if a filter is unknown
      def filter(scope)
        hash_param(:filter).reduce(scope) do |filtered, (name, value)|
          if (custom = @resource.filters[name])
            custom.call(filtered, value)
          elsif @resource.attributes.include?(name.to_sym)
            filtered.where(name => filter_values(value))
          else
            raise Error.new("#{@resource.type} can't be filtered by #{name}", parameter: "filter[#{name}]")
          end
        end
      end

      # @param scope [ActiveRecord::Relation] the records to page through
      # @return [Array(Array<ActiveRecord::Base>, Boolean)] the records in
      #   this page, and whether there are more after it
      def paginate(scope)
        scope = scope.reorder(:id)
        scope = scope.where(scope.arel_table[:id].gt(after)) if after
        records = scope.limit(page_size + 1).to_a
        [records.first(page_size), records.size > page_size]
      end

      # @param type [String] a resource type
      # @return [Array<String>, nil] the attributes and relationships to
      #   include in resources of the type, or +nil+ for all of them
      def fields(type)
        @fields[type]
      end

      # @return [Array<Relationship>] the relationships whose resources to
      #   include in the document
      attr_reader :includes

      private

      # JSON:API reserves parameter names made only of lowercase letters.
      def check_parameters
        @params.each_key do |name|
          next unless name.match?(/\A[a-z]+\z/) && %w[filter page fields include].exclude?(name)

          detail = name == 'sort' ? 'Sorting is not supported' : "Unknown query parameter #{name}"
          raise Error.new(detail, parameter: name)
        end
      end

      def filter_values(value)
        values = value.to_s.split(',', -1).map(&:presence)
        values.empty? ? [nil] : values
      end

      def hash_param(name)
        value = @params.fetch(name, {})
        raise Error.new("#{name} must be given as #{name}[...]", parameter: name.to_s) unless value.is_a?(Hash)

        value
      end

      def parse_page
        page = hash_param(:page)
        unknown = page.keys - %w[size after]
        raise Error.new("Unknown page parameter #{unknown.first}", parameter: "page[#{unknown.first}]") if unknown.any?

        [parse_integer(page, 'size', 1..MAX_PAGE_SIZE) || DEFAULT_PAGE_SIZE, parse_integer(page, 'after', 0..)]
      end

      def parse_integer(page, name, range)
        return unless page.key?(name)

        value = Integer(page[name].to_s, 10, exception: false)
        return value if value && range.cover?(value)

        raise Error.new("page[#{name}] must be an integer in #{range}", parameter: "page[#{name}]")
      end

      def parse_fields
        hash_param(:fields).to_h do |type, names|
          resource = JsonApi.resources[type] or raise Error.new("Unknown type #{type}", parameter: "fields[#{type}]")
          names = names.to_s.split(',')
          unknown = names - resource.field_names
          raise Error.new("#{type} has no field #{unknown.first}", parameter: "fields[#{type}]") if unknown.any?

          [type, names]
        end
      end

      def parse_includes
        @params.fetch(:include, '').to_s.split(',').uniq.map do |name|
          @resource.relationships[name] or
            raise Error.new("#{@resource.type} has no relationship #{name}", parameter: 'include')
        end
      end
    end
  end
end

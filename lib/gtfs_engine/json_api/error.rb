# frozen_string_literal: true

module GtfsEngine
  module JsonApi
    # An error to report to the client, as a JSON:API error object.
    class Error < StandardError
      # @return [Integer] the HTTP status code
      attr_reader :status

      # @return [String] a short summary of the problem
      attr_reader :title

      # @return [String, nil] the query parameter which caused the problem
      attr_reader :parameter

      # @param detail [String] an explanation of this occurrence of the
      #   problem
      # @param status [Integer] the HTTP status code
      # @param title [String] a short summary of the problem
      # @param parameter [String, nil] the query parameter which caused the
      #   problem
      def initialize(detail, status: 400, title: 'Invalid query parameter', parameter: nil)
        super(detail)
        @status = status
        @title = title
        @parameter = parameter
      end

      # @return [Hash] this error as a JSON:API error object
      def to_h
        { status: status.to_s, title:, detail: message, source: parameter && { parameter: } }.compact
      end
    end
  end
end

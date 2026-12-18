# frozen_string_literal: true

# Helpers for requesting and reading JSON:API documents.
module JsonApiHelpers
  # @return [Hash] the response's JSON:API document
  def document
    JSON.parse(response.body)
  end

  # @return [Array<String>] the IDs of the resources in the primary data
  def ids
    document.fetch('data').pluck('id')
  end

  # @return [Array<Hash>] the response's errors
  def errors
    document.fetch('errors')
  end
end

RSpec.configure { |config| config.include JsonApiHelpers, type: :request }

# frozen_string_literal: true

module GtfsEngine
  # Serves the records imported from each file in a feed, as JSON:API resources.
  # The resource type is given by the route.
  class RecordsController < ApplicationController
    # GET /:data_set_id/:type
    def index
      render_document(data_set) do
        records, more = query.paginate(query.filter(resource.scope(data_set)))
        document.collection(records, links: page_links(records, more))
      end
    end

    # GET /:data_set_id/:type/:id
    def show
      render_document data_set do
        document.single(resource.find(data_set, params[:id]))
      end
    end

    private

    def resource
      @resource ||= JsonApi.resource(params[:resource])
    end

    def query
      @query ||= JsonApi::Query.new(resource, request.query_parameters)
    end

    def document
      JsonApi::Document.new(resource:, data_set:, query:, base_url: data_set_base_url)
    end

    def page_links(records, more)
      links = { self: collection_url(request.query_parameters), first: page_url }
      links[:next] = page_url(after: records.last.id) if more
      links
    end

    # @return [String] the URL of a page of this collection, with the same
    #   filters and page size
    def page_url(after: nil)
      page = { 'size' => query.page_size.to_s, 'after' => after&.to_s }.compact
      collection_url(request.query_parameters.merge('page' => page))
    end

    def collection_url(params)
      url = "#{data_set_base_url}/#{resource.type}"
      params.empty? ? url : "#{url}?#{params.to_query}"
    end
  end
end

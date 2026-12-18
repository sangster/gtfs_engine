# frozen_string_literal: true

module GtfsEngine
  # The base of the engine's controllers, which serve a read-only JSON:API.
  class ApplicationController < ActionController::API
    rescue_from JsonApi::Error, with: :render_error
    rescue_from ActiveRecord::RecordNotFound do |error|
      render_error JsonApi::Error.new(not_found_detail(error),
                                      status: 404, title: 'Not found')
    end

    private

    # @return [DataSet] the data set named by the +data_set_id+ parameter
    def data_set
      @data_set ||= DataSet.locate!(params[:data_set_id])
    end

    # @return [String] the URL of the data set, under which its resources are
    def data_set_base_url
      data_set_url(data_set_id: data_set.id)
    end

    # Render a JSON:API document, unless the client's cached copy is fresh.
    #
    # Imported data never changes, so responses can be cached, and are
    # revalidated by the data set and the request's query.
    def render_document(etag)
      expires_in GtfsEngine.config.cache_max_age, public: true
      return unless stale?(etag: [etag, request.query_string], last_modified: data_set_timestamp, public: true)

      render json: yield, content_type: JsonApi::MEDIA_TYPE
    end

    def data_set_timestamp
      data_set.updated_at
    end

    def render_error(error)
      render json: { errors: [error.to_h] }, status: error.status,
             content_type: JsonApi::MEDIA_TYPE
    end

    def not_found_detail(error)
      if error.model == DataSet.name
        "No data set #{params[:data_set_id]}"
      else
        "No #{params[:resource]} #{params[:id]}"
      end
    end
  end
end

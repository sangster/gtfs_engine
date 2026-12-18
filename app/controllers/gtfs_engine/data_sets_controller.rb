# frozen_string_literal: true

module GtfsEngine
  # Serves the imported data sets, as JSON:API +data_sets+ resources.
  class DataSetsController < ApplicationController
    # The attributes of a data set resource.
    ATTRIBUTES = %i[name title url etag created_at].freeze

    # GET /
    #
    # Lists every data set, newest first. +filter[name]+ lists only a source's
    # data sets.
    def index
      expires_in GtfsEngine.config.cache_max_age, public: true

      sets = DataSet.order(created_at: :desc, id: :desc)
      sets = sets.where(name: params.dig(:filter, :name).to_s.split(',')) if params.dig(:filter, :name)
      return unless stale?(sets, public: true)

      render json: { data: sets.map { |set| resource_object(set) }, links: { self: request.original_url } },
             content_type: JsonApi::MEDIA_TYPE
    end

    # GET /:data_set_id
    #
    # Shows a data set, by its ID, or the newest data set of a source, by its
    # name. Its relationships link to its records, with their counts.
    def show
      render_document(data_set) do
        { data: resource_object(data_set, counts: true), links: { self: data_set_base_url } }
      end
    end

    private

    def resource_object(set, counts: false)
      base_url = data_set_url(data_set_id: set.id)
      {
        type: 'data_sets',
        id: set.id.to_s,
        attributes: ATTRIBUTES.index_with { |name| set[name] },
        relationships: relationships(set, base_url, counts),
        links: { self: base_url }
      }
    end

    def relationships(set, base_url, counts)
      DataSet::FILES.values.to_h do |association|
        object = { links: { related: "#{base_url}/#{association}" } }
        object[:meta] = { count: set.public_send(association).count } if counts
        [association, object]
      end
    end
  end
end

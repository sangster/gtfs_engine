# frozen_string_literal: true

GtfsEngine::Engine.routes.draw do
  # GTFS identifiers may contain dots, which would otherwise be read as a
  # format extension.
  identifier = %r{[^/]+}

  scope format: false, constraints: { data_set_id: identifier, id: identifier } do
    get '/', to: 'data_sets#index', as: :data_sets
    get '/:data_set_id', to: 'data_sets#show', as: :data_set

    GtfsEngine::JsonApi.resources.each_key do |type|
      get "/:data_set_id/#{type}", to: 'records#index', defaults: { resource: type }
      get "/:data_set_id/#{type}/:id", to: 'records#show', defaults: { resource: type }
    end
  end
end

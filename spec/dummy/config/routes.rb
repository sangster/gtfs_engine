# frozen_string_literal: true

Rails.application.routes.draw do
  mount GtfsEngine::Engine, at: '/gtfs'
end

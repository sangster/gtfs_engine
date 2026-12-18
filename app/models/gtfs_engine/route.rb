# frozen_string_literal: true

module GtfsEngine
  # A route, from +routes.txt+.
  class Route < ApplicationRecord
    include FeedRecord

    belongs_to_feed :agency, foreign_key: :agency_id, inverse_of: :routes
    has_many_in_feed :trips, foreign_key: :route_id, inverse_of: :route
    has_many_in_feed :fare_rules, foreign_key: :route_id, inverse_of: :route
  end
end

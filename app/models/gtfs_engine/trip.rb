# frozen_string_literal: true

module GtfsEngine
  # A trip, from +trips.txt+.
  class Trip < ApplicationRecord
    include FeedRecord

    belongs_to_feed :route, foreign_key: :route_id, inverse_of: :trips
    belongs_to_feed :calendar, foreign_key: :service_id, inverse_of: :trips
    has_many_in_feed :stop_times, foreign_key: :trip_id, inverse_of: :trip
    has_many_in_feed :frequencies, foreign_key: :trip_id, inverse_of: :trip
    has_many_in_feed :shape_points, class_name: 'GtfsEngine::Shape',
                                    foreign_key: :shape_id, inverse_of: false
  end
end

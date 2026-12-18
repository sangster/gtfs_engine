# frozen_string_literal: true

module GtfsEngine
  # A stop, station, or other location, from +stops.txt+.
  class Stop < ApplicationRecord
    include FeedRecord

    belongs_to_feed :parent_station_record, class_name: 'GtfsEngine::Stop', foreign_key: :parent_station,
                                            primary_key: :stop_id, inverse_of: :child_stops
    has_many_in_feed :child_stops, class_name: 'GtfsEngine::Stop', foreign_key: :parent_station,
                                   primary_key: :stop_id, inverse_of: :parent_station_record
    has_many_in_feed :stop_times, foreign_key: :stop_id, inverse_of: :stop
    has_many_in_feed :transfers_from, class_name: 'GtfsEngine::Transfer', foreign_key: :from_stop_id,
                                      primary_key: :stop_id, inverse_of: :from_stop
    has_many_in_feed :transfers_to, class_name: 'GtfsEngine::Transfer', foreign_key: :to_stop_id,
                                    primary_key: :stop_id, inverse_of: :to_stop
  end
end

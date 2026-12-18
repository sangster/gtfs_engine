# frozen_string_literal: true

module GtfsEngine
  # A stop on a trip, from +stop_times.txt+.
  class StopTime < ApplicationRecord
    include FeedRecord

    belongs_to_feed :trip, foreign_key: :trip_id, inverse_of: :stop_times
    belongs_to_feed :stop, foreign_key: :stop_id, inverse_of: :stop_times
  end
end

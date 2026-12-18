# frozen_string_literal: true

module GtfsEngine
  # A trip's headway, from +frequencies.txt+.
  class Frequency < ApplicationRecord
    include FeedRecord

    belongs_to_feed :trip, foreign_key: :trip_id, inverse_of: :frequencies
  end
end

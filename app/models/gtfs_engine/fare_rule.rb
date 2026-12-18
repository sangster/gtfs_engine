# frozen_string_literal: true

module GtfsEngine
  # A rule for applying a fare, from +fare_rules.txt+.
  class FareRule < ApplicationRecord
    include FeedRecord

    belongs_to_feed :fare_attribute, foreign_key: :fare_id, inverse_of: :fare_rules
    belongs_to_feed :route, foreign_key: :route_id, inverse_of: :fare_rules
  end
end

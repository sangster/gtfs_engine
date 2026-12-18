# frozen_string_literal: true

module GtfsEngine
  # A fare, from +fare_attributes.txt+.
  class FareAttribute < ApplicationRecord
    include FeedRecord

    has_many_in_feed :fare_rules, foreign_key: :fare_id, inverse_of: :fare_attribute
  end
end

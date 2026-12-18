# frozen_string_literal: true

module GtfsEngine
  # An agency, from +agency.txt+.
  class Agency < ApplicationRecord
    include FeedRecord

    has_many_in_feed :routes, foreign_key: :agency_id, inverse_of: :agency
  end
end

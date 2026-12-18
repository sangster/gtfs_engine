# frozen_string_literal: true

module GtfsEngine
  # A point along a shape, from +shapes.txt+. Every point of a shape shares its
  # +shape_id+.
  class Shape < ApplicationRecord
    include FeedRecord
  end
end

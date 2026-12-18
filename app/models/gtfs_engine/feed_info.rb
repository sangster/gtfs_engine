# frozen_string_literal: true

module GtfsEngine
  # Information about the feed, from +feed_info.txt+.
  class FeedInfo < ApplicationRecord
    include FeedRecord
  end
end

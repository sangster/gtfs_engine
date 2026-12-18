# frozen_string_literal: true

module GtfsEngine
  # A transfer between stops, from +transfers.txt+.
  class Transfer < ApplicationRecord
    include FeedRecord

    belongs_to_feed :from_stop, class_name: 'GtfsEngine::Stop', foreign_key: :from_stop_id, primary_key: :stop_id,
                                inverse_of: :transfers_from
    belongs_to_feed :to_stop, class_name: 'GtfsEngine::Stop', foreign_key: :to_stop_id, primary_key: :stop_id,
                              inverse_of: :transfers_to
  end
end

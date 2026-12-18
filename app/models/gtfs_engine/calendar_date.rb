# frozen_string_literal: true

module GtfsEngine
  # An exception to a service's calendar, from +calendar_dates.txt+.
  class CalendarDate < ApplicationRecord
    include FeedRecord

    # The service's weekly schedule. A service may be defined only by its
    # dates, in which case it has none.
    belongs_to_feed :calendar, foreign_key: :service_id, inverse_of: :calendar_dates
  end
end

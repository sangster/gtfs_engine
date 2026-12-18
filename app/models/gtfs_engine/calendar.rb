# frozen_string_literal: true

module GtfsEngine
  # A service's weekly schedule, from +calendar.txt+.
  class Calendar < ApplicationRecord
    include FeedRecord

    # The names of the day-of-week columns, indexed by +Date#wday+.
    DAYS = %w[sunday monday tuesday wednesday thursday friday saturday].freeze

    has_many_in_feed :calendar_dates, foreign_key: :service_id, inverse_of: :calendar
    has_many_in_feed :trips, foreign_key: :service_id, inverse_of: :calendar

    # The +exception_type+ values of a {CalendarDate}.
    EXCEPTION_TYPES = { added: 1, removed: 2 }.freeze

    # The calendars of the services which run on a date: those whose date range
    # and day of the week include it, unless a {CalendarDate} removes the
    # service that day, and those a {CalendarDate} adds that day.
    #
    # A service which is defined only in +calendar_dates.txt+ has no calendar,
    # so it isn't included.
    #
    # @param date [Date]
    # @return [ActiveRecord::Relation<Calendar>]
    def self.active_on(date)
      scheduled = arel_table[:start_date].lteq(date)
                                         .and(arel_table[:end_date].gteq(date))
                                         .and(arel_table[DAYS.fetch(date.wday)].eq(true))

      where(scheduled.and(exception_on(date, :removed).not).or(exception_on(date, :added)))
    end

    # @param date [Date]
    # @param type [Symbol] +:added+ or +:removed+
    # @return [Arel::Nodes::Exists] a condition that a calendar's service has
    #   an exception of the given type on the date
    def self.exception_on(date, type)
      dates = CalendarDate.arel_table
      CalendarDate.unscoped
                  .where(date:, exception_type: EXCEPTION_TYPES.fetch(type))
                  .where(dates[:data_set_id].eq(arel_table[:data_set_id]))
                  .where(dates[:service_id].eq(arel_table[:service_id]))
                  .arel.exists
    end
    private_class_method :exception_on
  end
end

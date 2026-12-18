# frozen_string_literal: true

module GtfsEngine
  # One import of a GTFS feed. Every record imported from the feed belongs to
  # it, so several versions of a feed, or several feeds, can be stored at once.
  class DataSet < ApplicationRecord
    # The associations to the records imported from each file, by filename.
    FILES = {
      agency: :agencies,
      stops: :stops,
      routes: :routes,
      trips: :trips,
      stop_times: :stop_times,
      calendar: :calendars,
      calendar_dates: :calendar_dates,
      fare_attributes: :fare_attributes,
      fare_rules: :fare_rules,
      shapes: :shapes,
      frequencies: :frequencies,
      transfers: :transfers,
      feed_info: :feed_infos
    }.freeze

    FILES.each_value { |association| has_many association, dependent: :delete_all }

    validates :name, :title, :url, :etag, presence: true

    # Find a data set by its ID, or the newest data set of a source, by the
    # source's name.
    #
    # @param param [String, Integer] a data set's ID, or a source's name
    # @return [DataSet]
    # @raise [ActiveRecord::RecordNotFound] if there is no such data set
    def self.locate!(param)
      return find(param) if param.to_s.match?(/\A\d+\z/)

      where(name: param.to_s).order(created_at: :desc, id: :desc).first!
    end
  end
end

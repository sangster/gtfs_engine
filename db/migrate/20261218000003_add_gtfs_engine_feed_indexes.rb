# frozen_string_literal: true

# Adds indexes for finding records by their GTFS identifiers within a feed,
# which is how the API and the models' associations look them up.
class AddGtfsEngineFeedIndexes < ActiveRecord::Migration[7.2]
  INDEXES = {
    gtfs_engine_agencies: %i[agency_id],
    gtfs_engine_stops: %i[stop_id parent_station],
    gtfs_engine_routes: %i[route_id agency_id],
    gtfs_engine_trips: %i[trip_id route_id service_id],
    gtfs_engine_stop_times: %i[trip_id stop_id],
    gtfs_engine_calendars: %i[service_id],
    gtfs_engine_calendar_dates: %i[service_id date],
    gtfs_engine_fare_attributes: %i[fare_id],
    gtfs_engine_fare_rules: %i[fare_id route_id],
    gtfs_engine_shapes: %i[shape_id],
    gtfs_engine_frequencies: %i[trip_id],
    gtfs_engine_transfers: %i[from_stop_id to_stop_id]
  }.freeze

  def change
    INDEXES.each do |table, columns|
      columns.each { |column| add_index table, [:data_set_id, column] }
    end
  end
end

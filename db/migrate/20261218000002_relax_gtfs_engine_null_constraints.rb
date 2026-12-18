# frozen_string_literal: true

# Allows nulls in columns which the GTFS reference doesn't always require.
class RelaxGtfsEngineNullConstraints < ActiveRecord::Migration[7.2]
  COLUMNS = {
    gtfs_engine_routes: %i[route_short_name route_long_name], # Only one of them is required
    gtfs_engine_stops: %i[stop_name stop_lat stop_lon],       # Not required for generic nodes and boarding areas
    gtfs_engine_stop_times: %i[stop_id arrival_time departure_time], # Not required for flexible services
    gtfs_engine_transfers: %i[from_stop_id to_stop_id] # Not required for trip-to-trip transfers
  }.freeze

  def change
    COLUMNS.each do |table, columns|
      columns.each { |column| change_column_null table, column, true }
    end
  end
end

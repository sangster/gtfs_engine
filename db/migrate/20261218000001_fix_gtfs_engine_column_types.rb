# frozen_string_literal: true

# Fixes columns created with the wrong type.
class FixGtfsEngineColumnTypes < ActiveRecord::Migration[7.2]
  def up
    # GTFS identifiers and URLs are strings, not integers.
    change_column :gtfs_engine_stops, :parent_station, :string
    change_column :gtfs_engine_routes, :route_url, :string

    # Times are H:MM:SS, like in stop_times. As integers, only their hour was
    # kept, so the existing values are discarded.
    %i[start_time end_time].each do |column|
      remove_column :gtfs_engine_frequencies, column
      add_column :gtfs_engine_frequencies, column, :string, null: false, default: ''
      change_column_default :gtfs_engine_frequencies, column, from: '', to: nil
    end

    # Currency amounts must be exact.
    change_column :gtfs_engine_fare_attributes, :price, :decimal, precision: 20, scale: 6
  end

  # Restores the original column types. Values which can't be converted back
  # (strings in integer columns) are discarded, as they were never usable.
  def down
    change_column :gtfs_engine_fare_attributes, :price, :float

    %i[start_time end_time].each do |column|
      remove_column :gtfs_engine_frequencies, column
      add_column :gtfs_engine_frequencies, column, :integer, null: false, default: 0
      change_column_default :gtfs_engine_frequencies, column, from: 0, to: nil
    end

    { gtfs_engine_routes: :route_url, gtfs_engine_stops: :parent_station }.each do |table, column|
      remove_column table, column
      add_column table, column, :integer
    end
  end
end

# frozen_string_literal: true

require 'rails_helper'

# The columns fixed by the 2026 migrations.
RSpec.describe 'The engine schema' do # rubocop:disable RSpec/DescribeClass
  def column(model, name)
    model.columns_hash.fetch(name.to_s)
  end

  it 'stores GTFS identifiers and URLs as strings' do
    expect([column(GtfsEngine::Stop, :parent_station), column(GtfsEngine::Route, :route_url)].map(&:type))
      .to eq %i[string string]
  end

  it 'stores frequency times as strings' do
    expect(%i[start_time end_time].map { |name| column(GtfsEngine::Frequency, name).type }).to eq %i[string string]
  end

  it 'stores prices as decimals' do
    expect(column(GtfsEngine::FareAttribute, :price)).to have_attributes(type: :decimal, precision: 20, scale: 6)
  end

  it 'allows nulls in columns the GTFS reference does not always require' do
    columns = [column(GtfsEngine::Route, :route_short_name), column(GtfsEngine::Stop, :stop_lat),
               column(GtfsEngine::StopTime, :arrival_time), column(GtfsEngine::Transfer, :from_stop_id)]
    expect(columns.map(&:null)).to all be true
  end

  it 'indexes GTFS identifiers within each data set' do
    indexes = ActiveRecord::Base.connection.indexes(:gtfs_engine_stop_times).map(&:columns)
    expect(indexes).to include(%w[data_set_id trip_id], %w[data_set_id stop_id])
  end
end

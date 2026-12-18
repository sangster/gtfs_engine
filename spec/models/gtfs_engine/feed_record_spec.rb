# frozen_string_literal: true

require 'rails_helper'

# Associations between records match GTFS identifiers within a data set only.
RSpec.describe GtfsEngine::FeedRecord do
  let!(:first_set) { import_feed(:first) }
  let!(:second_set) { import_feed(:second) }

  def trip(set, trip_id = 'AB1')
    set.trips.find_by!(trip_id:)
  end

  it 'finds associated records in the same data set' do
    expect(trip(second_set).route.data_set).to eq second_set
  end

  it 'finds associated collections in the same data set' do
    expect(trip(first_set).stop_times.map(&:data_set).uniq).to eq [first_set]
  end

  it 'preloads associated records in the same data set' do
    trips = GtfsEngine::Trip.where(trip_id: 'AB1').includes(:route, :calendar).order(:id)
    expect(trips.map { |t| t.route.data_set_id }).to eq [first_set.id, second_set.id]
  end

  it 'links the associations of every model' do
    expect(trip(first_set)).to have_attributes(calendar: have_attributes(service_id: 'FULLW'),
                                               frequencies: [], shape_points: [])
  end

  it 'links stops to their stop times' do
    stop = first_set.stops.find_by!(stop_id: 'STAGECOACH')
    expect(stop.stop_times.map(&:trip_id)).to contain_exactly('STBA', 'CITY1')
  end

  it 'links frequencies to their trips' do
    expect(first_set.frequencies.first.trip.trip_id).to eq 'STBA'
  end

  it 'links fares, routes, and agencies' do
    expect(first_set.agencies.first.routes.count).to eq 5
    expect(first_set.routes.first.agency.agency_id).to eq 'DTA'
  end
end

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GtfsEngine::JsonApi::Resource do
  subject(:resource) { GtfsEngine::JsonApi.resource('trips') }

  it { is_expected.to have_attributes(type: 'trips', id_column: :trip_id, model: GtfsEngine::Trip) }

  it "lists its model's columns as attributes, except its IDs" do
    expect(resource.attributes).to include(:trip_id, :route_id)
    expect(resource.attributes).not_to include(:id, :data_set_id)
  end

  it 'lists its attributes and relationships as fields' do
    expect(resource.field_names).to include('trip_headsign', 'route', 'calendar')
  end

  it 'has a resource for each file the engine imports' do
    expect(GtfsEngine::JsonApi.resources.keys).to match_array(GtfsEngine::DataSet::FILES.values.map(&:to_s))
  end

  it "relates only to resources identified by the relationship's key" do
    GtfsEngine::JsonApi.resources.each_value do |res|
      res.relationships.each_value do |relationship|
        expect(relationship.resource.id_column).to eq(relationship.foreign_key).or eq(:stop_id)
      end
    end
  end

  it { expect { GtfsEngine::JsonApi.resource('nopes') }.to raise_error KeyError }
end

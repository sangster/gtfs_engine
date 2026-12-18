# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Data sets' do
  let!(:data_set) { import_feed }

  describe 'GET /' do
    before do
      import_feed(:other)
      get '/gtfs'
    end

    it 'lists the data sets, newest first' do
      expect(document['data'].map { |set| set.dig('attributes', 'name') }).to eq %w[other sample]
    end

    it 'responds with a JSON:API document' do
      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq 'application/vnd.api+json'
    end

    it 'describes each data set, and links to its records' do
      set = document['data'].last
      expect(set).to include('type' => 'data_sets', 'id' => data_set.id.to_s,
                             'links' => { 'self' => "http://www.example.com/gtfs/#{data_set.id}" })
      expect(set['attributes']).to include('name' => 'sample', 'title' => 'Sample', 'url' => 'feed.zip')
      expect(set.dig('relationships',
                     'stops')).to eq('links' => { 'related' => "http://www.example.com/gtfs/#{data_set.id}/stops" })
    end

    it "lists a source's data sets with filter[name]" do
      get '/gtfs', params: { filter: { name: 'other' } }
      expect(document['data'].size).to eq 1
    end
  end

  describe 'GET /:data_set_id' do
    it 'shows a data set by its ID' do
      get "/gtfs/#{data_set.id}"
      expect(document.dig('data', 'id')).to eq data_set.id.to_s
    end

    it "shows a source's newest data set by its name" do
      newer = import_feed(path: build_zip(fixture_files, name: 'newer.zip'))
      get '/gtfs/sample'
      expect(document.dig('data', 'id')).to eq newer.id.to_s
    end

    it 'counts the records of each type' do
      get '/gtfs/sample'
      expect(document.dig('data', 'relationships', 'stop_times', 'meta')).to eq('count' => 8)
    end

    it 'responds 404 for an unknown data set' do
      get '/gtfs/nope'
      expect(response).to have_http_status(:not_found)
      expect(errors).to eq [{ 'status' => '404', 'title' => 'Not found', 'detail' => 'No data set nope' }]
    end
  end
end

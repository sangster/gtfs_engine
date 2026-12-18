# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Records' do
  let!(:data_set) { import_feed }
  let(:base) { "http://www.example.com/gtfs/#{data_set.id}" }

  describe 'GET /:data_set_id/:type' do
    it 'lists the records' do
      get '/gtfs/sample/routes'
      expect(ids).to eq %w[AB BFC STBA CITY AAMV]
      expect(response.media_type).to eq 'application/vnd.api+json'
    end

    it 'describes each record as a resource' do
      get '/gtfs/sample/stops'
      expect(document['data'].first).to include(
        'type' => 'stops', 'id' => 'FUR_CREEK_RES', 'links' => { 'self' => "#{base}/stops/FUR_CREEK_RES" },
        'attributes' => include('stop_name' => 'Furnace Creek Resort (Demo)', 'stop_lat' => 36.425288)
      )
    end

    it 'identifies records without a GTFS identifier by their database ID' do
      get '/gtfs/sample/stop_times'
      expect(ids.first).to eq data_set.stop_times.minimum(:id).to_s
    end

    it 'gives relationships' do
      get '/gtfs/sample/trips'
      expect(document['data'].first['relationships']).to eq(
        'route' => { 'data' => { 'type' => 'routes', 'id' => 'AB' }, 'links' => { 'related' => "#{base}/routes/AB" } },
        'calendar' => { 'data' => { 'type' => 'calendars', 'id' => 'FULLW' },
                        'links' => { 'related' => "#{base}/calendars/FULLW" } }
      )
    end

    it 'gives empty relationships' do
      get '/gtfs/sample/stops'
      expect(document['data'].first['relationships']).to eq('parent' => { 'data' => nil })
    end

    it 'serves every resource type' do
      GtfsEngine::JsonApi.resources.each_key do |type|
        get "/gtfs/sample/#{type}"
        expect(response).to have_http_status(:ok), "#{type}: #{response.status}"
      end
    end

    it "doesn't list another data set's records" do
      import_feed(:other)
      get '/gtfs/sample/routes'
      expect(ids.size).to eq 5
    end

    describe 'filtering' do
      it 'filters by attribute' do
        get '/gtfs/sample/trips', params: { filter: { route_id: 'AB' } }
        expect(ids).to eq %w[AB1 AB2]
      end

      it 'matches any of several comma-separated values' do
        get '/gtfs/sample/routes', params: { filter: { route_id: 'AB,CITY' } }
        expect(ids).to eq %w[AB CITY]
      end

      it 'matches missing values with an empty value' do
        get '/gtfs/sample/routes', params: { filter: { route_desc: '' } }
        expect(ids.size).to eq 5
      end

      it 'combines filters' do
        get '/gtfs/sample/trips', params: { filter: { route_id: 'AB', direction_id: '1' } }
        expect(ids).to eq %w[AB2]
      end

      it 'filters calendars by the date they are active on' do
        get '/gtfs/sample/calendars', params: { filter: { date: '2007-06-09' } }
        expect(ids).to eq %w[FULLW WE]
      end

      it 'refuses an invalid date' do
        get '/gtfs/sample/calendars', params: { filter: { date: '2007-06-31' } }
        expect(errors.first).to include('detail' => '"2007-06-31" is not a date, like 2026-12-31',
                                        'source' => { 'parameter' => 'filter[date]' })
      end

      it 'refuses an unknown filter' do
        get '/gtfs/sample/stops', params: { filter: { nope: 'x' } }
        expect(response).to have_http_status(:bad_request)
        expect(errors).to eq [{ 'status' => '400', 'title' => 'Invalid query parameter',
                                'detail' => "stops can't be filtered by nope",
                                'source' => { 'parameter' => 'filter[nope]' } }]
      end
    end

    describe 'pagination' do
      it 'gives pages of the requested size, linking to the next' do
        get '/gtfs/sample/stop_times', params: { page: { size: 3 } }
        expect(ids.size).to eq 3
        expect(document['links']['next']).to include('page%5Bafter%5D=', 'page%5Bsize%5D=3')
      end

      it 'follows the next links through every record' do
        seen = []
        url = '/gtfs/sample/stop_times?page[size]=3'
        while url
          get url
          seen.concat(ids)
          url = document['links']['next']
        end
        expect(seen.size).to eq 8
      end

      it 'keeps filters in the page links' do
        get '/gtfs/sample/stop_times', params: { filter: { trip_id: 'CITY1' }, page: { size: 1 } }
        expect(document['links'].values_at('first', 'next')).to all include('filter%5Btrip_id%5D=CITY1')
      end

      it 'omits the next link on the last page' do
        get '/gtfs/sample/routes'
        expect(document['links']).to eq('self' => "#{base}/routes", 'first' => "#{base}/routes?page%5Bsize%5D=100")
      end

      [{ size: 0 }, { size: 1001 }, { size: 'x' }, { after: -1 }, { number: 2 }].each do |page|
        it "refuses page #{page}" do
          get '/gtfs/sample/routes', params: { page: }
          expect(response).to have_http_status(:bad_request)
          expect(errors.first['source']['parameter']).to eq "page[#{page.keys.first}]"
        end
      end
    end

    describe 'sparse fieldsets' do
      it 'gives only the requested fields' do
        get '/gtfs/sample/trips', params: { fields: { trips: 'trip_headsign,route' } }
        resource = document['data'].first
        expect(resource['attributes']).to eq('trip_headsign' => 'to Bullfrog')
        expect(resource['relationships'].keys).to eq %w[route]
      end

      it 'refuses an unknown field' do
        get '/gtfs/sample/trips', params: { fields: { trips: 'nope' } }
        expect(errors.first['detail']).to eq 'trips has no field nope'
      end

      it 'refuses an unknown type' do
        get '/gtfs/sample/trips', params: { fields: { nopes: 'a' } }
        expect(errors.first['detail']).to eq 'Unknown type nopes'
      end
    end

    describe 'including related resources' do
      it 'includes each related resource once' do
        get '/gtfs/sample/trips', params: { include: 'route,calendar' }
        included = document['included'].map { |r| r.values_at('type', 'id') }
        expect(included).to contain_exactly(%w[routes AB], %w[routes STBA], %w[routes CITY], %w[calendars FULLW])
      end

      it 'applies sparse fieldsets to included resources' do
        get '/gtfs/sample/trips', params: { include: 'route', fields: { routes: 'route_long_name' } }
        expect(document['included'].first['attributes']).to eq('route_long_name' => 'Airport - Bullfrog')
      end

      it "doesn't repeat resources in the primary data" do
        data_set.stops.find_by!(stop_id: 'BEATTY_AIRPORT').update!(parent_station: 'STAGECOACH')
        get '/gtfs/sample/stops', params: { include: 'parent' }
        expect(document['included']).to eq []
      end

      it 'refuses an unknown relationship' do
        get '/gtfs/sample/trips', params: { include: 'route.agency' }
        expect(errors.first).to include('detail' => 'trips has no relationship route.agency',
                                        'source' => { 'parameter' => 'include' })
      end
    end

    it 'refuses sorting' do
      get '/gtfs/sample/routes', params: { sort: 'route_id' }
      expect(errors.first['detail']).to eq 'Sorting is not supported'
    end

    it 'refuses unknown JSON:API parameters, but allows implementation-specific ones' do
      get '/gtfs/sample/routes', params: { nope: '1' }
      expect(response).to have_http_status(:bad_request)
      get '/gtfs/sample/routes', params: { _cache: '1' }
      expect(response).to have_http_status(:ok)
    end

    it 'refuses a parameter family given as a plain value' do
      get '/gtfs/sample/routes?filter=x'
      expect(errors.first['detail']).to eq 'filter must be given as filter[...]'
    end
  end

  describe 'GET /:data_set_id/:type/:id' do
    it 'shows a record by its GTFS identifier' do
      get '/gtfs/sample/stops/STAGECOACH'
      expect(document['data']).to include('type' => 'stops', 'id' => 'STAGECOACH')
      expect(document['links']).to eq('self' => "#{base}/stops/STAGECOACH")
    end

    it 'shows a record by its database ID' do
      frequency = data_set.frequencies.first
      get "/gtfs/sample/frequencies/#{frequency.id}"
      expect(document.dig('data', 'attributes', 'start_time')).to eq frequency.start_time
    end

    it 'includes related resources' do
      get "/gtfs/sample/stop_times/#{data_set.stop_times.first.id}", params: { include: 'trip,stop' }
      expect(document['included'].pluck('type')).to contain_exactly('trips', 'stops')
    end

    it 'accepts identifiers containing dots' do
      data_set.stops.create!(stop_id: 'A.B', stop_name: 'Dotted')
      get '/gtfs/sample/stops/A.B'
      expect(document.dig('data', 'id')).to eq 'A.B'
    end

    it 'responds 404 for an unknown record' do
      get '/gtfs/sample/stops/NOPE'
      expect(response).to have_http_status(:not_found)
      expect(errors.first['detail']).to eq 'No stops NOPE'
    end
  end

  describe 'caching' do
    it 'lets clients cache responses' do
      get '/gtfs/sample/routes'
      expect(response.headers['Cache-Control']).to include('public', 'max-age=3600')
    end

    it 'uses the configured max age' do
      GtfsEngine.config.cache_max_age = 60
      get '/gtfs/sample/routes'
      expect(response.headers['Cache-Control']).to include('max-age=60')
    end

    it 'responds 304 when the client has the current version' do
      get '/gtfs/sample/routes'
      get '/gtfs/sample/routes', headers: { 'If-None-Match' => response.headers['ETag'] }
      expect(response).to have_http_status(:not_modified)
    end

    it 'gives a different version for a different query' do
      get '/gtfs/sample/routes'
      etag = response.headers['ETag']
      get '/gtfs/sample/routes', params: { page: { size: 1 } }, headers: { 'If-None-Match' => etag }
      expect(response).to have_http_status(:ok)
    end
  end
end

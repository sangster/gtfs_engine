# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GtfsEngine::Importer do
  describe 'importing a feed' do
    let(:data_set) { import_feed }

    it 'creates a data set for the source' do
      expect(data_set).to have_attributes(name: 'sample', title: 'Sample', url: 'feed.zip')
    end

    it 'identifies a local feed by its filename and modification time, not its directory' do
      expect(data_set.etag).to start_with('feed.zip-')
    end

    it 'imports the rows of every file it has a table for' do
      counts = GtfsEngine::DataSet::FILES.values.index_with { |name| data_set.public_send(name).count }
      expect(counts).to include(agencies: 1, stops: 5, routes: 5, trips: 5, stop_times: 8, calendars: 2,
                                calendar_dates: 1, fare_attributes: 2, frequencies: 2)
    end

    it "casts values to their columns' types" do
      expect(data_set.calendars.find_by!(service_id: 'WE'))
        .to have_attributes(monday: false, saturday: true, start_date: Date.new(2007, 1, 1))
      expect(data_set.fare_attributes.find_by!(fare_id: 'p').price).to eq BigDecimal('1.25')
      expect(data_set.stop_times.first).to have_attributes(stop_sequence: 1, arrival_time: '6:00:00')
    end

    it 'keeps empty values as nil' do
      expect(data_set.routes.find_by!(route_id: 'AB').route_desc).to be_nil
    end
  end

  it "uses the source's title" do
    GtfsEngine.config.source(:sample) { |source| source.title = 'Demo Transit' }
    expect(import_feed.title).to eq 'Demo Transit'
  end

  it 'stores the URL of a remote feed' do
    importer = described_class.new(GtfsReader::Config::Source.new(:remote).tap do |s|
      s.url = 'https://example.com/f.zip'
    end)
    expect(importer.start('"etag"')).to have_attributes(url: 'https://example.com/f.zip', etag: '"etag"')
  end

  it 'ignores columns its tables lack' do
    files = fixture_files
    files['stops.txt'] = files['stops.txt'].sub("\n", ",platform_code\n").gsub(/(?<=\S)\n/, ",P1\n")
    data_set = import_feed(path: build_zip(files))
    expect(data_set.stops.count).to eq 5
  end

  it 'skips a version of the feed which has already been imported' do
    path = build_zip
    import_feed(path:)
    expect { import_feed(path:) }.not_to change(GtfsEngine::DataSet, :count)
  end

  it 'imports nothing if the feed is invalid' do
    path = build_zip(fixture_files.except('routes.txt'))
    expect { import_feed(path:) }.to raise_error(GtfsReader::RequiredFilenamesMissing)
    expect(GtfsEngine::DataSet.count).to eq 0
  end

  it 'imports nothing if a batch fails' do
    files = fixture_files
    files['trips.txt'] += "AB,FULLW,AB3,,,,,,\n" * 3
    allow(GtfsEngine::Trip).to receive(:insert_all!).and_raise(ActiveRecord::StatementInvalid, 'boom')
    expect { import_feed(path: build_zip(files)) }.to raise_error(ActiveRecord::StatementInvalid)
    expect(GtfsEngine::Stop.count).to eq 0
  end

  it 'inserts rows in batches of the configured size' do
    GtfsEngine.config.batch_size = 2
    allow(GtfsEngine::Stop).to receive(:insert_all!).and_call_original
    import_feed
    expect(GtfsEngine::Stop).to have_received(:insert_all!).exactly(3).times
  end

  it 'refuses a batch before the import starts' do
    importer = described_class.new(GtfsReader::Config::Source.new(:early))
    expect { importer.import(:stops, nil) }.to raise_error RuntimeError, 'early: import not started'
  end
end

# frozen_string_literal: true

require 'rails_helper'
require 'rake'

RSpec.describe 'gtfs_engine rake tasks' do # rubocop:disable RSpec/DescribeClass
  before(:all) do # rubocop:disable RSpec/BeforeAfterAll
    Rake.application = Rake::Application.new
    Rake::Task.define_task(:environment)
    load GtfsEngine::Engine.root.join('lib/tasks/gtfs_engine_tasks.rake')
  end

  def output_of(task, *args)
    Rake::Task[task].reenable
    capture = StringIO.new
    $stdout = capture
    Rake::Task[task].invoke(*args)
    capture.string
  ensure
    $stdout = STDOUT
  end

  describe 'gtfs_engine:update' do
    before do
      path = build_zip
      GtfsEngine.config.source(:sample) { |source| source.path = path }
    end

    it 'imports the named source, verbosely' do
      Rake::Task['gtfs_engine:update'].reenable
      Rake::Task['gtfs_engine:update'].invoke('sample')
      expect(GtfsEngine::DataSet.pluck(:name)).to eq ['sample']
      expect(GtfsEngine.config.reader.verbose).to be true
    end

    it 'imports every source' do
      Rake::Task['gtfs_engine:update'].reenable
      Rake::Task['gtfs_engine:update'].invoke
      expect(GtfsEngine::DataSet.count).to eq 1
    end
  end

  describe 'gtfs_engine:data_sets' do
    let!(:data_set) { import_feed }

    it 'lists the data sets' do
      expect(output_of('gtfs_engine:data_sets:list')).to include("sample\n  #{data_set.id}: feed.zip-")
    end

    it 'counts the records in a data set' do
      expect(output_of('gtfs_engine:data_sets:count', data_set.id.to_s)).to include('stop_times: 8')
    end

    it 'deletes a data set and its records' do
      expect(output_of('gtfs_engine:data_sets:delete',
                       data_set.id.to_s)).to include("Deleted sample data set #{data_set.id}")
      expect([GtfsEngine::DataSet.count, GtfsEngine::Stop.count]).to eq [0, 0]
    end
  end
end

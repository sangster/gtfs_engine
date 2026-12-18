# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GtfsEngine::Configuration do
  subject(:config) { described_class.new(reader:) }

  let(:reader) { GtfsReader::Configuration.new }

  it { is_expected.to have_attributes(batch_size: 1_000, cache_max_age: 3600, source_names: []) }

  it 'uses the default GtfsReader configuration by default' do
    expect(described_class.new.reader).to be GtfsReader.config
  end

  describe '#source' do
    it 'defines a GtfsReader source, with handlers for each file the engine imports' do
      source = config.source(:halifax)
      expect(reader.sources[:halifax]).to be source
      expect(source.handlers.keys).to eq GtfsEngine::DataSet::FILES.keys
      expect(source.before_callback).to be_a Proc
    end

    it 'yields the source' do
      expect { |b| config.source(:halifax, &b) }.to yield_with_args(GtfsReader::Config::Source)
    end

    it 'lets handlers be added or replaced' do
      config.source(:halifax) { |source| source.on(:pathways) { nil } }
      expect(config.source(:halifax).handlers.keys).to include(:pathways)
    end

    it 'installs the handlers once' do
      config.source(:halifax) { |source| source.on(:stops) { nil } }
      config.source(:halifax)
      expect(config.source(:halifax).handler(:stops)).to be_a GtfsReader::Handlers::RowHandler
    end

    it 'remembers the names of its sources' do
      config.source(:a)
      config.source(:b)
      expect(config.source_names).to eq %i[a b]
    end
  end

  describe '#update_all' do
    it 'updates each source' do
      config.source(:a)
      config.source(:b)
      allow(reader).to receive(:update)
      config.update_all
      expect(reader).to have_received(:update).with(:a).ordered
      expect(reader).to have_received(:update).with(:b).ordered
    end
  end

  describe '#update' do
    it { expect { config.update(:nope) }.to raise_error GtfsReader::UnknownSourceError }
  end
end

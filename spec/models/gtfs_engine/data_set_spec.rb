# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GtfsEngine::DataSet do
  def create_set(name, etag)
    described_class.create!(name:, title: name.titleize, url: 'https://example.com/feed.zip', etag:)
  end

  it 'requires its attributes' do
    expect(described_class.new).not_to be_valid
  end

  describe '.locate!' do
    let!(:old) { create_set('halifax', 'v1') }
    let!(:new) { create_set('halifax', 'v2') }

    it 'finds a data set by its ID' do
      expect(described_class.locate!(old.id.to_s)).to eq old
    end

    it "finds a source's newest data set by its name" do
      expect(described_class.locate!('halifax')).to eq new
    end

    it { expect { described_class.locate!('nope') }.to raise_error ActiveRecord::RecordNotFound }
    it { expect { described_class.locate!('0') }.to raise_error ActiveRecord::RecordNotFound }
  end

  describe '#destroy' do
    it 'deletes the records imported with it' do
      set = import_feed
      set.destroy!
      expect(GtfsEngine::DataSet::FILES.values.map { |name| set.public_send(name).count }).to all be_zero
    end
  end
end

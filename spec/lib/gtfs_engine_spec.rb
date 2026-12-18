# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GtfsEngine do
  it { expect(GtfsEngine::VERSION).to match(/\A\d+\.\d+\.\d+/) }

  it 'has a configuration' do
    expect(described_class.config).to be_a(GtfsEngine::Configuration).and be described_class.config
  end

  it 'yields its configuration' do
    expect { |b| described_class.configure(&b) }.to yield_with_args(described_class.config)
  end

  it 'returns its configuration' do
    expect(described_class.configure).to be described_class.config
  end

  it 'replaces its configuration when reset' do
    old = described_class.config
    described_class.reset_config!
    expect(described_class.config).not_to be old
  end

  it 'delegates updates to its configuration' do
    allow(described_class.config).to receive_messages(update: nil, update_all: nil)
    described_class.update(:a)
    described_class.update_all
    expect(described_class.config).to have_received(:update).with(:a)
    expect(described_class.config).to have_received(:update_all)
  end
end

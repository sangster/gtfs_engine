# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GtfsEngine::JsonApi::Error do
  it 'is a 400 for a query parameter by default' do
    expect(described_class.new('bad', parameter: 'page[size]').to_h)
      .to eq(status: '400', title: 'Invalid query parameter', detail: 'bad', source: { parameter: 'page[size]' })
  end

  it 'omits the source without a parameter' do
    expect(described_class.new('gone', status: 404, title: 'Not found').to_h)
      .to eq(status: '404', title: 'Not found', detail: 'gone')
  end
end

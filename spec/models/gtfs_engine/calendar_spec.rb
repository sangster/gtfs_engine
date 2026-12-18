# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GtfsEngine::Calendar do
  let!(:data_set) { import_feed }

  def active_on(date)
    data_set.calendars.active_on(Date.iso8601(date)).pluck(:service_id).sort
  end

  describe '.active_on' do
    it 'includes calendars running on the day of the week' do
      expect(active_on('2007-06-05')).to eq %w[FULLW] # A Tuesday
    end

    it 'includes every calendar running on a weekend day' do
      expect(active_on('2007-06-09')).to eq %w[FULLW WE] # A Saturday
    end

    it 'excludes calendars outside their date range' do
      expect(active_on('2011-01-01')).to eq []
    end

    it 'excludes services removed on the date' do
      expect(active_on('2007-06-04')).to eq [] # FULLW is removed in calendar_dates.txt
    end

    it 'includes services added on the date' do
      data_set.calendar_dates.create!(service_id: 'WE', date: '2007-06-05', exception_type: 1)
      expect(active_on('2007-06-05')).to eq %w[FULLW WE]
    end

    it "ignores other data sets' exceptions" do
      other = import_feed(:other)
      other.calendar_dates.create!(service_id: 'FULLW', date: '2007-06-05', exception_type: 2)
      expect(active_on('2007-06-05')).to eq %w[FULLW]
    end
  end
end

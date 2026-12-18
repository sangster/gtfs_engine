# frozen_string_literal: true

require 'spec_helper'

ENV['RAILS_ENV'] = 'test'
require_relative 'dummy/config/environment'
require 'rspec/rails'

# Build the test database from the engine's migrations, as an application would
# after installing them.
database = Rails.root.join('db/test.sqlite3')
FileUtils.rm_f(database)
ActiveRecord::Migration.verbose = false
ActiveRecord::MigrationContext.new(GtfsEngine::Engine.root.join('db/migrate')).migrate

Dir[File.join(__dir__, 'support', '**', '*.rb')].each { |f| require f }

RSpec.configure do |config|
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.include GtfsHelpers

  # Isolate every example from the global configuration, and quiet GtfsReader.
  config.before do
    GtfsReader.reset_config!
    GtfsEngine.reset_config!
    GtfsReader::Log.logger = Logger.new(nil)
  end

  config.after do
    FileUtils.remove_entry(@spec_tmpdir) if @spec_tmpdir
    GtfsReader::Log.logger = nil
  end
end

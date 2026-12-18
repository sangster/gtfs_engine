# frozen_string_literal: true

require_relative 'lib/gtfs_engine/version'

Gem::Specification.new do |spec|
  spec.name = 'gtfs_engine'
  spec.version = GtfsEngine::VERSION
  spec.authors = ['Jon Sangster']
  spec.email = ['jon@ertt.ca']

  spec.summary = 'A Rails engine which imports GTFS feeds and serves them as a JSON:API'
  spec.description = <<~DESC.tr("\n", ' ').strip
    A Rails engine which imports General Transit Feed Specification (GTFS)
    feeds into your application's database, with gtfs_reader, and serves them
    through a read-only JSON:API, with filtering, pagination, sparse
    fieldsets, and related resources.
  DESC
  spec.homepage = 'https://github.com/sangster/gtfs_engine'
  spec.license = 'GPL-2.0-or-later'
  spec.required_ruby_version = '>= 3.3'

  spec.metadata = {
    'homepage_uri' => spec.homepage,
    'changelog_uri' => "#{spec.homepage}/blob/master/CHANGELOG.org",
    'bug_tracker_uri' => "#{spec.homepage}/issues",
    'documentation_uri' => "https://rubydoc.info/gems/gtfs_engine/#{spec.version}",
    'rubygems_mfa_required' => 'true'
  }

  spec.files = Dir['{app,config,db,lib}/**/*', 'CHANGELOG.org', 'LICENSE', 'README.org']
  spec.require_paths = ['lib']
  spec.extra_rdoc_files = %w[README.org CHANGELOG.org]

  spec.add_dependency 'actionpack', '>= 7.2', '< 9'
  spec.add_dependency 'activerecord', '>= 7.2', '< 9'
  spec.add_dependency 'gtfs_reader', '~> 5.0'
  spec.add_dependency 'railties', '>= 7.2', '< 9'
end

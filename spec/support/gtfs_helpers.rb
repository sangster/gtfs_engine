# frozen_string_literal: true

require 'tmpdir'
require 'zip'

# Helpers for building GTFS feeds and importing them.
module GtfsHelpers
  FIXTURES = File.expand_path('../fixtures', __dir__)

  # @return [Hash{String => String}] the files of a fixture directory, by name
  def fixture_files(dir = 'sample-feed')
    Dir[File.join(FIXTURES, dir, '*.txt')].to_h { |path| [File.basename(path), File.read(path)] }
  end

  # @return [String] a temporary directory, removed after the example
  def spec_tmpdir
    @spec_tmpdir ||= Dir.mktmpdir('gtfs_engine_spec')
  end

  # @param files [Hash{String => String}] the contents of each entry, by name
  # @param name [String] the zip's filename
  # @return [String] the path of a new zip file
  def build_zip(files = fixture_files, name: 'feed.zip')
    File.join(spec_tmpdir, name).tap do |path|
      Zip::OutputStream.open(path) do |zip|
        files.each do |entry, contents|
          zip.put_next_entry(entry)
          zip.write(contents)
        end
      end
    end
  end

  # Import a feed as a source.
  #
  # @param name [Symbol] the source's name
  # @param path [String] the feed's zip file
  # @return [GtfsEngine::DataSet] the newest data set of the source
  def import_feed(name = :sample, path: build_zip)
    GtfsEngine.config.source(name) { |source| source.path = path }
    GtfsEngine.update(name)
    GtfsEngine::DataSet.locate!(name)
  end
end

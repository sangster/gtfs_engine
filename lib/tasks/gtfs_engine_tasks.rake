# frozen_string_literal: true

namespace :gtfs_engine do
  desc 'Import every source, or only the named one'
  task :update, [:name] => :environment do |_, args|
    GtfsEngine.config.reader.verbose = true

    if args.name
      GtfsEngine.update(args.name.to_sym)
    else
      GtfsEngine.update_all
    end
  end

  namespace :data_sets do
    desc 'List the imported data sets'
    task list: :environment do
      GtfsEngine::DataSet.order(:name, :created_at).group_by(&:name).each do |name, sets|
        puts name
        sets.each { |set| puts "  #{set.id}: #{set.etag} imported #{set.created_at} from #{set.url}" }
      end
    end

    desc 'Count the records in a data set, by its ID'
    task :count, [:id] => :environment do |_, args|
      set = GtfsEngine::DataSet.find(args.fetch(:id))
      width = GtfsEngine::DataSet::FILES.values.map { |name| name.to_s.length }.max

      puts "#{set.name} #{set.etag}"
      GtfsEngine::DataSet::FILES.each_value do |association|
        puts "  #{association.to_s.rjust(width)}: #{set.public_send(association).count}"
      end
    end

    desc 'Delete a data set, by its ID, and every record imported with it'
    task :delete, [:id] => :environment do |_, args|
      set = GtfsEngine::DataSet.find(args.fetch(:id))
      set.destroy!
      puts "Deleted #{set.name} data set #{set.id} (#{set.etag})"
    end
  end
end

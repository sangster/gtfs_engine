# frozen_string_literal: true

source 'https://rubygems.org'

gemspec

# The Rails version under test. CI also tests older versions, with the
# Gemfiles in gemfiles/.
gem 'rails', '~> 8.1.0' unless @rails_given

group :development, :test do
  gem 'debug', '~> 1.9'
  gem 'irb', '~> 1.14'
  gem 'rake', '~> 13.2'
  gem 'sqlite3', '>= 2.1'
end

group :development do
  gem 'org-ruby', '~> 0.9', require: false # Renders README.org in YARD
  gem 'rubocop', '~> 1.72', require: false
  gem 'rubocop-rails', '~> 2.30', require: false
  gem 'rubocop-rake', '~> 0.7', require: false
  gem 'rubocop-rspec', '~> 3.5', require: false
  gem 'rubocop-rspec_rails', '~> 2.31', require: false
  gem 'yard', '~> 0.9', require: false
end

group :test do
  gem 'rspec-rails', '~> 8.0'
  gem 'simplecov', require: false
end

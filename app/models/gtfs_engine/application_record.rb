# frozen_string_literal: true

module GtfsEngine
  # The base class of the engine's models.
  class ApplicationRecord < ActiveRecord::Base
    self.abstract_class = true
  end
end

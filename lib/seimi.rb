# frozen_string_literal: true

require_relative "seimi/version"
require_relative "seimi/errors"
require_relative "seimi/elements"
require_relative "seimi/kanji"
require_relative "seimi/sangi"
require_relative "seimi/formula"
require_relative "seimi/equation"

module Seimi
  def self.molar_mass(formula)
    Formula.parse(formula).molar_mass
  end
end

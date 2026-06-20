# frozen_string_literal: true

require_relative "elements"
require_relative "errors"
require_relative "isotopes"

module Seimi
  class Formula
    Component = Struct.new(:symbol, :element, :balance_symbol, :count, :atomic_mass, keyword_init: true) do
      def total_mass
        atomic_mass * count
      end
    end

    attr_reader :composition, :balance_composition, :charge

    def self.parse(source)
      Parser.new(source).parse
    end

    def initialize(source, composition, balance_composition, components, charge)
      @source = source
      @composition = composition
      @balance_composition = balance_composition
      @components = components
      @charge = charge
    end

    def molar_mass
      @components.sum(0.0) { |component| component.total_mass }
    end

    def breakdown
      @components.map do |component|
        [component.symbol, component.count, component.total_mass]
      end
    end

    def charged?
      !charge.zero?
    end

    def to_s
      @source
    end

    def to_kobun
      require_relative "kanji"
      require_relative "sangi"

      lines = ["〔#{self} 解剖の覚〕"]
      @components.each do |component|
        name = ELEMENTS.fetch(component.element).last
        lines << "一、#{name}(#{component.symbol}) #{Kanji.decimal(component.total_mass, 3)} 匁掛ける#{Kanji.from_i(component.count)}つ"
      end
      lines << "電荷 #{Kanji.rational(charge)} に候" if charged?
      lines << "〆て 分子の量 凡そ#{Kanji.decimal(molar_mass, 3)} に候"
      lines << Sangi.render(molar_mass.round)
      lines << "右の如く相違なく候 也"
      lines.join("\n")
    end
  end
end

require_relative "formula/parser"

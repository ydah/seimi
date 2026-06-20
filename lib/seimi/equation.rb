# frozen_string_literal: true

require_relative "errors"
require_relative "formula"

module Seimi
  class Equation
    CHARGE_BALANCE_SYMBOL = "電荷"

    Result = Struct.new(:coefficients, :species, :lhs_size, :matrix, :elements, keyword_init: true) do
      def to_s
        "#{format_side(0...lhs_size)} -> #{format_side(lhs_size...species.length)}"
      end

      def to_kobun
        require_relative "kanji"

        left = kobun_terms(0...lhs_size).join(" ")
        right = kobun_terms(lhs_size...species.length).join(" ")
        "#{left} を合せ、#{right} と成り申し候(洋数字にて #{self}) 也"
      end

      private

      def format_side(range)
        range.map { |index| format_term(coefficients[index], species[index]) }.join(" + ")
      end

      def format_term(coefficient, formula)
        coefficient == 1 ? formula : "#{coefficient}#{formula}"
      end

      def kobun_terms(range)
        range.map do |index|
          coefficient = coefficients[index]
          coefficient == 1 ? species[index] : "#{Kanji.from_i(coefficient)}#{species[index]}"
        end
      end
    end

    class << self
      def balance(source)
        lhs, rhs = split_equation(source)
        lhs_species = parse_species(lhs)
        rhs_species = parse_species(rhs)
        species = lhs_species + rhs_species
        lhs_size = lhs_species.length
        formulas = species.map { |item| Formula.parse(item) }
        elements, matrix = build_matrix(formulas, lhs_size)
        coefficients = nullspace_coefficients(matrix)

        Result.new(
          coefficients: coefficients,
          species: species,
          lhs_size: lhs_size,
          matrix: matrix.map(&:dup),
          elements: elements
        )
      end

      private

      def split_equation(source)
        parts = String(source).split(/->|→|=/, -1)
        raise ParseError, MSG_EQUATION_DELIMITER unless parts.length == 2

        lhs = parts[0].strip
        rhs = parts[1].strip
        raise ParseError, MSG_EQUATION_DELIMITER if lhs.empty? || rhs.empty?

        [lhs, rhs]
      end

      def parse_species(side)
        separator = /\s+\+\s+/
        raw_items = if side.match?(separator)
                      side.split(separator)
                    else
                      side.split(/(?<=[A-Za-z0-9)\]⁺⁻+\-])\+(?=\d*[A-Z(\[\^])/)
                    end

        items = raw_items.map do |item|
          item.strip.sub(/\A\d+\s*/, "")
        end
        raise ParseError, MSG_EQUATION_DELIMITER if items.any?(&:empty?)

        items
      end

      def build_matrix(formulas, lhs_size)
        elements = []
        formulas.each do |formula|
          formula.balance_composition.each_key do |symbol|
            elements << symbol unless elements.include?(symbol)
          end
        end
        elements << CHARGE_BALANCE_SYMBOL if formulas.any?(&:charged?)

        matrix = elements.map do |symbol|
          formulas.each_with_index.map do |formula, index|
            sign = index < lhs_size ? 1 : -1
            count = symbol == CHARGE_BALANCE_SYMBOL ? formula.charge : formula.balance_composition.fetch(symbol, 0)
            Rational(sign * count, 1)
          end
        end

        [elements, matrix]
      end

      def nullspace_coefficients(matrix)
        rref_matrix, pivot_columns = rref(matrix)
        column_count = matrix.first&.length || 0
        free_columns = (0...column_count).to_a - pivot_columns
        raise UnbalancedError, MSG_UNBALANCED_NO_SOLUTION if free_columns.empty?

        vector = Array.new(column_count, Rational(0))
        free_columns.each { |column| vector[column] = Rational(1) }

        pivot_columns.each_with_index.reverse_each do |pivot_column, row|
          sum = free_columns.sum(Rational(0)) do |free_column|
            rref_matrix[row][free_column] * vector[free_column]
          end
          vector[pivot_column] = -sum
        end

        integers = rational_vector_to_integers(vector)
        first = integers.find { |value| !value.zero? }
        integers.map! { |value| -value } if first&.negative?
        raise UnbalancedError, MSG_UNBALANCED_NON_POSITIVE if integers.any? { |value| value <= 0 }

        divisor = integers.map(&:abs).reduce(0) { |gcd, value| gcd.gcd(value) }
        integers.map { |value| value / divisor }
      end

      def rref(matrix)
        work = matrix.map(&:dup)
        row_count = work.length
        column_count = work.first&.length || 0
        pivot_columns = []
        row = 0

        (0...column_count).each do |column|
          pivot_row = (row...row_count).find { |candidate| !work[candidate][column].zero? }
          next unless pivot_row

          work[row], work[pivot_row] = work[pivot_row], work[row] unless row == pivot_row
          pivot = work[row][column]
          (0...column_count).each { |index| work[row][index] /= pivot }

          (0...row_count).each do |other_row|
            next if other_row == row

            factor = work[other_row][column]
            next if factor.zero?

            (0...column_count).each do |index|
              work[other_row][index] -= factor * work[row][index]
            end
          end

          pivot_columns << column
          row += 1
          break if row == row_count
        end

        [work, pivot_columns]
      end

      def rational_vector_to_integers(vector)
        lcm = vector.map(&:denominator).reduce(1) { |multiple, denominator| multiple.lcm(denominator) }
        vector.map { |value| (value * lcm).to_i }
      end
    end
  end
end

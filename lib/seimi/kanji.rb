# frozen_string_literal: true

module Seimi
  module Kanji
    DIGITS = %w[〇 一 二 三 四 五 六 七 八 九].freeze
    PARSE_DIGITS = DIGITS.each_with_index.to_h.merge("零" => 0).freeze
    SMALL_UNITS = { "十" => 10, "百" => 100, "千" => 1000 }.freeze
    LARGE_UNITS = [["兆", 1_000_000_000_000], ["億", 100_000_000], ["万", 10_000]].freeze

    module_function

    def from_i(number)
      integer = Integer(number)
      return "零" if integer.zero?
      return "負#{from_i(-integer)}" if integer.negative?

      groups = []
      while integer.positive?
        groups << integer % 10_000
        integer /= 10_000
      end

      groups.each_with_index.filter_map do |group, index|
        next if group.zero?

        "#{under_10000(group)}#{large_unit_at(index)}"
      end.reverse.join
    end

    def to_i(text)
      source = String(text)
      return 0 if source == "零" || source == "〇"

      negative = source.start_with?("負")
      source = source.delete_prefix("負")
      total = 0

      LARGE_UNITS.each do |unit, scale|
        next unless source.include?(unit)

        head, source = source.split(unit, 2)
        total += under_10000_to_i(head) * scale
      end

      total += under_10000_to_i(source)
      negative ? -total : total
    end

    def rational(value)
      rational = Rational(value)
      return from_i(rational.numerator) if rational.denominator == 1

      numerator = rational.numerator
      sign = numerator.negative? ? "負" : ""
      "#{sign}#{from_i(rational.denominator)}分の#{from_i(numerator.abs)}"
    end

    def decimal(value, digits = 3)
      formatted = format("%.#{digits}f", value)
      integer, fraction = formatted.split(".", 2)
      "#{from_i(integer.to_i)}・#{fraction.chars.map { |char| DIGITS[char.to_i] }.join}"
    end

    def under_10000(number)
      integer = Integer(number)
      raise ArgumentError, "out of range" if integer.negative? || integer >= 10_000

      thousands, rem = integer.divmod(1000)
      hundreds, rem = rem.divmod(100)
      tens, ones = rem.divmod(10)

      [
        unit_part(thousands, "千"),
        unit_part(hundreds, "百"),
        unit_part(tens, "十"),
        ones.positive? ? DIGITS[ones] : nil
      ].compact.join
    end

    def large_unit_at(index)
      case index
      when 0 then ""
      when 1 then "万"
      when 2 then "億"
      when 3 then "兆"
      else
        raise ArgumentError, "number is too large"
      end
    end

    def unit_part(value, unit)
      return nil if value.zero?
      return unit if value == 1

      "#{DIGITS[value]}#{unit}"
    end

    def under_10000_to_i(text)
      return 0 if text.empty?

      total = 0
      current = nil

      text.each_char do |char|
        if PARSE_DIGITS.key?(char)
          current = PARSE_DIGITS.fetch(char)
        elsif SMALL_UNITS.key?(char)
          total += (current || 1) * SMALL_UNITS.fetch(char)
          current = nil
        else
          raise ArgumentError, "unknown kanji digit: #{char}"
        end
      end

      total + (current || 0)
    end
  end
end

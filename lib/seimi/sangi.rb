# frozen_string_literal: true

module Seimi
  module Sangi
    CELL_WIDTH = 5
    CELL_HEIGHT = 5

    module_function

    def render(number)
      digits = Integer(number).abs.digits.reverse
      cells = digits.each_with_index.map do |digit, index|
        power = digits.length - index - 1
        power.even? ? vertical_cell(digit) : horizontal_cell(digit)
      end

      [frame("┌", "┬", "┐", cells.length),
       *body_lines(cells),
       frame("└", "┴", "┘", cells.length)].join("\n")
    end

    def vertical_cell(digit)
      return empty_cell if digit.zero?

      rows = blank_cell
      if digit <= 5
        digit.times { |index| rows[index] = "  |  " }
      else
        rows[0] = " --- "
        (digit - 5).times { |index| rows[index + 1] = "  |  " }
      end
      rows
    end

    def horizontal_cell(digit)
      return empty_cell if digit.zero?

      rows = blank_cell
      if digit <= 5
        digit.times { |index| rows[CELL_HEIGHT - 1 - index] = " --- " }
      else
        rows[0] = "  |  "
        (digit - 5).times { |index| rows[CELL_HEIGHT - 1 - index] = " --- " }
      end
      rows
    end

    def body_lines(cells)
      (0...CELL_HEIGHT).map do |line|
        "│#{cells.map { |cell| cell[line] }.join("│")}│"
      end
    end

    def frame(left, middle, right, count)
      "#{left}#{Array.new(count, "─" * CELL_WIDTH).join(middle)}#{right}"
    end

    def blank_cell
      Array.new(CELL_HEIGHT, " " * CELL_WIDTH)
    end

    def empty_cell
      ["     ", "     ", " [ ] ", "     ", "     "]
    end
  end
end

# frozen_string_literal: true

module Seimi
  MSG_UNKNOWN_ELEMENT = "見知らぬ元素に候: 「%s」。当絡繰の知る元素は百十八種に候"
  MSG_PARSE_INVALID_CHAR = "化学式に置き難き字に候: 「%s」"
  MSG_UNCLOSED_PAREN = "括弧、閉じざるままに候。今一度式を改め給え"
  MSG_EQUATION_DELIMITER = "反応式は「->」にて左右に分かち給うべく候"
  MSG_UNBALANCED_NO_SOLUTION = "この式、釣り合いの術なく候。元素の出入りを確かめ給え"
  MSG_UNBALANCED_NON_POSITIVE = "割合の数、乱れたり。式に紛れあるやに候"

  class Error < StandardError; end
  class ParseError < Error; end
  class UnknownElementError < Error; end
  class UnbalancedError < Error; end
end

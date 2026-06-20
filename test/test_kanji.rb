# frozen_string_literal: true

require_relative "test_helper"

class TestKanji < Minitest::Test
  def test_from_i_and_to_i_round_trip
    [0, 7, 10, 58, 100, 1858, 10_005, 27_682_574_402].each do |number|
      assert_equal number, Seimi::Kanji.to_i(Seimi::Kanji.from_i(number))
    end
  end

  def test_specific_kanji
    assert_equal "千八百五十八", Seimi::Kanji.from_i(1858)
    assert_equal 1858, Seimi::Kanji.to_i("千八百五十八")
  end

  def test_rational
    assert_equal "三分の一", Seimi::Kanji.rational(Rational(1, 3))
  end
end

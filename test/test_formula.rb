# frozen_string_literal: true

require_relative "test_helper"

class TestFormula < Minitest::Test
  def test_molar_mass_shortcut
    assert_in_delta 18.015, Seimi.molar_mass("H2O"), 0.001
  end

  def test_parenthesized_formula
    assert_equal({ "Ca" => 1, "O" => 2, "H" => 2 }, Seimi::Formula.parse("Ca(OH)2").composition)
  end

  def test_nested_count_formula
    assert_equal({ "Mg" => 3, "P" => 2, "O" => 8 }, Seimi::Formula.parse("Mg3(PO4)2").composition)
  end

  def test_unknown_element_message
    error = assert_raises(Seimi::UnknownElementError) do
      Seimi::Formula.parse("Xx")
    end

    assert_equal format(Seimi::MSG_UNKNOWN_ELEMENT, "Xx"), error.message
    assert_equal 118, Seimi::ELEMENTS.length
  end

  def test_ion_charge
    sulfate = Seimi::Formula.parse("SO4^2-")
    ammonium = Seimi::Formula.parse("NH4+")
    iron = Seimi::Formula.parse("Fe3+")

    assert_equal({ "S" => 1, "O" => 4 }, sulfate.composition)
    assert_equal(-2, sulfate.charge)
    assert_equal({ "N" => 1, "H" => 4 }, ammonium.composition)
    assert_equal(1, ammonium.charge)
    assert_equal({ "Fe" => 1 }, iron.composition)
    assert_equal(3, iron.charge)
  end

  def test_hydrate_formula
    formula = Seimi::Formula.parse("CuSO4·5H2O")

    assert_equal({ "Cu" => 1, "S" => 1, "O" => 9, "H" => 10 }, formula.composition)
    assert_in_delta 249.677, formula.molar_mass, 0.001
  end

  def test_isotope_formula
    formula = Seimi::Formula.parse("[13C]H4")

    assert_equal({ "C" => 1, "H" => 4 }, formula.composition)
    assert_equal({ "13C" => 1, "H" => 4 }, formula.balance_composition)
    assert_in_delta 17.0353548351, formula.molar_mass, 0.000001
    assert_equal ["13C", 1, 13.0033548351], formula.breakdown.first
  end

  def test_exact_isotope_formula
    formula = Seimi::Formula.parse("[13C][1H]4")

    assert_in_delta 17.03465496402, formula.molar_mass, 0.000000001
  end

  def test_deuterium_and_tritium_aliases
    deuterium_water = Seimi::Formula.parse("D2O")
    tritium = Seimi::Formula.parse("T2")

    assert_equal({ "H" => 2, "O" => 1 }, deuterium_water.composition)
    assert_equal({ "2H" => 2, "O" => 1 }, deuterium_water.balance_composition)
    assert_in_delta 20.0272035562, deuterium_water.molar_mass, 0.000000001
    assert_equal({ "H" => 2 }, tritium.composition)
    assert_equal({ "3H" => 2 }, tritium.balance_composition)
  end

  def test_unknown_isotope
    assert_raises(Seimi::ParseError) do
      Seimi::Formula.parse("[999C]H4")
    end
  end
end

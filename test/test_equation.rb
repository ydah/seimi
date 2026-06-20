# frozen_string_literal: true

require_relative "test_helper"

class TestEquation < Minitest::Test
  def test_iron_oxide
    result = Seimi::Equation.balance("Fe + O2 -> Fe2O3")

    assert_equal [4, 3, 2], result.coefficients
    assert_equal ["Fe", "O2", "Fe2O3"], result.species
    assert_equal 2, result.lhs_size
    assert_equal ["Fe", "O"], result.elements
    assert_equal "4Fe + 3O2 -> 2Fe2O3", result.to_s
  end

  def test_propane
    result = Seimi::Equation.balance("C3H8 + O2 -> CO2 + H2O")

    assert_equal [1, 5, 3, 4], result.coefficients
  end

  def test_permanganate_and_hydrochloric_acid
    result = Seimi::Equation.balance("KMnO4 + HCl -> KCl + MnCl2 + H2O + Cl2")

    assert_equal [2, 16, 2, 2, 8, 5], result.coefficients
  end

  def test_unbalanced
    assert_raises(Seimi::UnbalancedError) do
      Seimi::Equation.balance("H2 -> H2O")
    end
  end

  def test_matrix_contains_rational_values
    result = Seimi::Equation.balance("Fe + O2 -> Fe2O3")

    assert result.matrix.all? { |row| row.all? { |value| value.is_a?(Rational) } }
  end

  def test_ionic_equation_balances_charge
    result = Seimi::Equation.balance("Ag+ + Cl- -> AgCl")

    assert_equal [1, 1, 1], result.coefficients
    assert_includes result.elements, Seimi::Equation::CHARGE_BALANCE_SYMBOL
    assert_equal [Rational(1), Rational(-1), Rational(0)], result.matrix.last
  end

  def test_ionic_equation_without_spaces
    result = Seimi::Equation.balance("Ag++Cl-->AgCl")

    assert_equal [1, 1, 1], result.coefficients
    assert_equal ["Ag+", "Cl-", "AgCl"], result.species
  end

  def test_multivalent_ionic_equation_without_spaces
    result = Seimi::Equation.balance("Ba^2++SO4^2-->BaSO4")

    assert_equal [1, 1, 1], result.coefficients
    assert_equal ["Ba^2+", "SO4^2-", "BaSO4"], result.species
  end

  def test_hydrate_equation
    result = Seimi::Equation.balance("CuSO4·5H2O -> CuSO4 + H2O")

    assert_equal [1, 1, 5], result.coefficients
  end

  def test_isotope_labels_are_balanced_separately
    assert_raises(Seimi::UnbalancedError) do
      Seimi::Equation.balance("[13C]O2 -> CO2")
    end
  end
end

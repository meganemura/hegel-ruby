# frozen_string_literal: true

# The code under test. sig/cart.rbs states its types.
class Cart
  Line = Data.define(:name, :yen, :quantity)

  def initialize
    @lines = []
  end

  def add(name, yen, quantity: 1)
    @lines << Line.new(name: name, yen: yen, quantity: quantity)
    self
  end

  def total
    @lines.sum { |line| line.yen * line.quantity }
  end

  def names
    @lines.map(&:name).uniq
  end
end

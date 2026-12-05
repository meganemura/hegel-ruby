# frozen_string_literal: true

# Each draw here passes a value of the wrong type to Cart. Steep must report
# every one of them before a test runs; the types check in CI fails if it
# does not. This file is never run.
class CartMistakes < Minitest::Test
  def test_price_drawn_as_text
    Hegel.test do |tc|
      Cart.new.add("tea", tc.draw(text))
    end
  end

  def test_name_drawn_as_an_integer
    Hegel.test do |tc|
      Cart.new.add(tc.draw(integers), 100)
    end
  end

  def test_quantity_mapped_to_a_float
    Hegel.test do |tc|
      Cart.new.add("tea", 100, quantity: tc.draw(integers.map { |n| n / 2.0 }))
    end
  end

  def test_names_compared_with_integers
    Hegel.test do |tc|
      names = tc.draw(arrays(integers))
      names.each { |name| Cart.new.add(name, 100) }
    end
  end
end

# frozen_string_literal: true

require_relative "test_helper"

class CartTest < Minitest::Test
  def test_total_is_the_sum_of_each_line
    Hegel.test do |tc|
      # tc.draw hands back the generator's type: Array[[String, Integer, Integer]].
      lines = tc.draw(arrays(tuples(text, integers(min_value: 0, max_value: 10_000), integers(min_value: 1, max_value: 5))))
      cart = Cart.new
      lines.each { |name, yen, quantity| cart.add(name, yen, quantity: quantity) }

      assert_equal lines.sum { |_, yen, quantity| yen * quantity }, cart.total
    end
  end

  def test_names_holds_each_name_once
    Hegel.test do |tc|
      # map changes the type too: Generator[String] becomes Generator[Symbol]
      # and back, and Steep follows it.
      names = tc.draw(arrays(sampled_from(%i[tea cake]).map(&:to_s), min_size: 1))
      cart = Cart.new
      names.each { |name| cart.add(name, 100) }

      assert_equal names.uniq, cart.names
    end
  end
end

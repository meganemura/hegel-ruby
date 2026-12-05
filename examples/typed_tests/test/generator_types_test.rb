# frozen_string_literal: true

require_relative "test_helper"
require "date"
require "ipaddr"

# Holds each generator's signature to what it draws. Steep checks every
# assignment against its `@type var` line, and the run checks the same
# value's class, so a signature that drifts from the code fails one of the
# two.
class GeneratorTypesTest < Minitest::Test
  def test_each_generator_draws_the_type_its_signature_names
    Hegel.test(test_cases: 20) do |tc|
      # @type var flag: bool
      flag = tc.draw(booleans)
      assert_includes [true, false], flag

      # @type var int: Integer
      int = tc.draw(integers)
      assert_kind_of Integer, int

      # @type var float: Float
      float = tc.draw(floats)
      assert_kind_of Float, float

      # @type var strings: Array[String]
      strings = [tc.draw(text), tc.draw(characters), tc.draw(binary), tc.draw(from_regex("[a-z]+")),
        tc.draw(emails), tc.draw(urls), tc.draw(domains), tc.draw(uuids), tc.draw(times),
        tc.draw(date_strings), tc.draw(time_strings), tc.draw(datetime_strings)]
      strings.each { |string| assert_kind_of String, string }

      # @type var ints: Array[Integer]
      ints = tc.draw(arrays(integers, max_size: 3))
      ints.each { |n| assert_kind_of Integer, n }

      # @type var set: Set[String]
      set = tc.draw(sets(text, max_size: 3))
      assert_kind_of Set, set

      # @type var hash: Hash[String, Integer]
      hash = tc.draw(hashes(text, integers, max_size: 3))
      hash.each { |key, value| assert_kind_of(String, key) && assert_kind_of(Integer, value) }

      # @type var pair: [Integer, String]
      pair = tc.draw(tuples(integers, text))
      assert_kind_of Integer, pair[0]
      assert_kind_of String, pair[1]

      # @type var maybe: Integer?
      maybe = tc.draw(optional(integers))
      assert_kind_of Integer, maybe unless maybe.nil?

      # @type var either: Integer | String
      either = tc.draw(one_of(integers, text))
      assert [Integer, String].any? { |klass| either.is_a?(klass) }

      # @type var symbol: Symbol
      symbol = tc.draw(sampled_from(%i[a b c]))
      assert_kind_of Symbol, symbol

      # @type var picked: Integer
      picked = tc.draw(sampled_from((1..9).to_a))
      assert_kind_of Integer, picked

      # @type var orders: Array[Symbol]
      orders = tc.draw(permutations(1..3)).map { |n| :"n#{n}" } + tc.draw(subsequences(%i[a b c])) + tc.draw(samples(%i[a b c], max_size: 3))
      orders.each { |order| assert_kind_of Symbol, order }

      # @type var constant: Symbol
      constant = tc.draw(just(:fixed))
      assert_equal :fixed, constant

      # @type var date: Date
      date = tc.draw(dates)
      assert_kind_of Date, date

      # @type var time: Time
      time = tc.draw(datetimes)
      assert_kind_of Time, time

      # @type var address: IPAddr
      address = tc.draw(ip_addresses)
      assert_kind_of IPAddr, address

      # @type var nanoseconds: Integer
      nanoseconds = tc.draw(durations)
      assert_kind_of Integer, nanoseconds

      # @type var length: Integer
      length = tc.draw(text.map(&:length).filter(&:even?))
      assert_kind_of Integer, length

      # @type var built: [Integer, bool]
      built = tc.draw(composite do |c|
        [c.draw(integers), c.draw(booleans)] #: [Integer, bool]
      end)
      assert_kind_of Integer, built[0]

      # @type var depth: Integer
      depth = tc.draw(recursive(just(0), max_leaves: 5) { |inner| inner.map { |n| n + 1 } })
      assert_kind_of Integer, depth
    end
  end
end

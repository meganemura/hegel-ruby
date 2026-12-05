# 0039: Give each generator its value type in sig/

## Status

Accepted.

## Context

hegel-rust's `Generator<T>` trait, the model `lib/hegel/generator.rb` names for
`Hegel::Generator`, carries the type of the values a generator draws, so a
Rust test that passes a drawn value where another type belongs does not
build. Ruby has no
compiler in that place, but a project that writes RBS and runs Steep can
check its tests the same way, before they run, when the library's
signatures say what each draw returns.

`sig/hegel.rbs` already named every public method, but `Generator` took no
type argument and `TestCase#draw` returned `untyped`. A drawn value was
`untyped` to Steep, and Steep checks nothing about an `untyped` value: a test
could pass a drawn `String` to a method whose signature takes an `Integer`,
and Steep reported nothing.

## Decision

`Generator` takes one covariant type argument, `Generator[out T]`, the type
of the values a draw returns.

- `TestCase#draw` and `CompositeGenerator::BlockTestCase#draw` take a
  `Generator[T]` and return a `T`.
- `map` returns a `Generator[U]` for a block that returns a `U`, and `filter`
  keeps `T`.
- Each generator class names what it draws: `IntegerGenerator <
  Generator[Integer]`, `ArrayGenerator[T] < Generator[Array[T]]`,
  `HashGenerator[K, V] < Generator[Hash[K, V]]`, `OptionalGenerator[T] <
  Generator[T?]`, and so on. `one_of` over generators of different types
  draws their union, which Steep infers.
- RBS has no variadic generics, so `tuples` has one overload for each count
  from one to five generators, and an `Array[untyped]` overload past that.
- `deferred` cannot see its type, since the generator arrives later through
  `set`. It returns `DeferredGenerator[untyped]`, and a caller names the type
  with an annotation.
- `sampled_from`, `permutations`, `subsequences`, and `samples` take an
  `_Elements[T]`, the one method they call: `to_a`. An Array, a Set, a Hash,
  and a Range all fit. Writing this type showed that `sampled_from` also
  called `empty?`, which a Range lacks, so `sampled_from(1..9)` raised
  `NoMethodError` when drawn; it now reads `to_a` first, like the other
  three.
- `dates` draws a `Date` and `ip_addresses` an `IPAddr`. `sig/manifest.yaml`
  names the `date` and `ipaddr` signatures, so a project that loads this
  gem's signatures gets them too.

`examples/typed_tests` is a small project that type-checks its tests through
`library "hegeltest"`, the way a project that installs the gem does. Its
`mistakes/` directory holds tests that pass a drawn value of the wrong type,
and `steep_expectations.yml` holds the Steep error each one must produce.
`rake types` runs both checks and the example's tests, and the Types job in
CI runs `rake types`. The tests draw from every public generator and check
the class of each value at run time, so a signature that drifts from what
the code draws fails there even where Steep accepts it.

The signatures stay hand-written, and `lib/` is not checked against them.
Moving `lib/` to inline annotations is a separate decision; this one is
about what a caller's test code sees.

## Consequences

A project that adds its test directory to a Steep target finds a drawn value
used with the wrong type before the test runs. No runtime behaviour changes,
and the public interface ADR 0015 governs keeps its names, arguments, and
meanings: the types are what Ruby can offer a reader on top of it.

A new generator needs a type argument in `sig/hegel.rbs`, and a line in
`examples/typed_tests/test/generator_types_test.rb` that draws from it.

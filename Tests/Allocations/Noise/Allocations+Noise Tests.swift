#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Noise
    import Testing

    extension Allocations {
        static let key = Threefry.Key(2026, 11)
        static let line = Noise<1, Double>(seed: key)
        static let plane = Noise<2, Double>(seed: key)
        static let space = Noise<3, Double>(seed: key)
        static let grain = Noise<2, Double>.Grain(seed: key)
        // SAFETY: Only the serialized counted tests below read and write these.
        nonisolated(unsafe) static var cache = Noise<3, Double>.Cache()
        // SAFETY: Only the serialized counted tests below read and write these.
        nonisolated(unsafe) static var lineCache = Noise<1, Double>.Cache()
        // SAFETY: Only the serialized counted tests below read and write these.
        nonisolated(unsafe) static var wave = Noise<1, Double>.Wave(line)

        @Test
        func `Noise.init(seed:)`() {
            Self.record("Noise.init(seed:)", expected: 0) {
                Benchmark.consume(Noise<1, Double>(seed: Self.key))
                Benchmark.consume(Noise<2, Double>(seed: Self.key))
                Benchmark.consume(Noise<3, Double>(seed: Self.key))
                Benchmark.consume(Noise<4, Double>(seed: Self.key))
            }
        }

        @Test
        func `Noise.value(at:)`() {
            Self.record("Noise.value(at:)", expected: 0) {
                Benchmark.consume(Self.line.value(at: 0.3))
                Benchmark.consume(Self.space.value(at: Point(x: 0.3, y: 1.7, z: -2.4)))
            }
        }

        @Test
        func `Noise.value(at:cache:) at a coordinate`() {
            Self.record("Noise.value(at: Scalar, cache: inout Cache)", expected: 0) {
                Benchmark.consume(Self.line.value(at: 0.3, cache: &Self.lineCache))
            }
        }

        @Test
        func `Noise.value(at:cache:) at a point`() {
            Self.record("Noise.value(at: Point<N, Scalar>, cache: inout Cache)", expected: 0) {
                Benchmark.consume(Self.space.value(at: Point(x: 0.3, y: 1.7, z: -2.4), cache: &Self.cache))
            }
        }

        @Test
        func `Noise.value(at:gradient:)`() {
            Self.record("Noise.value(at:gradient:)", expected: 0) {
                Benchmark.consume(Self.plane.value(at: Point(x: 0.3, y: 1.7)) { _, _ in Vector([1, 0]) })
            }
        }

        @Test
        func `Noise.wave(at:)`() {
            Self.record("Noise.wave(at:)", expected: 0) { Benchmark.consume(Self.line.wave(at: 0.3)) }
        }

        @Test
        func `Noise.corner(_:of:)`() {
            Self.record("Noise.corner(_:of:)", expected: 0) {
                Benchmark.consume(Noise<3, Double>.corner(Ordinal(5), of: Vector([1, 2, 3])))
            }
        }

        @Test
        func `Noise.gradient(at:)`() {
            Self.record("Noise.gradient(at:)", expected: 0) { Benchmark.consume(Self.space.gradient(at: Vector([1, 2, 3]))) }
        }

        @Test
        func `Noise.Cache.init()`() {
            Self.record("Noise.Cache.init()", expected: 0) { Benchmark.consume(Noise<3, Double>.Cache()) }
        }

        @Test
        func `Noise.Wave.init(_:)`() {
            Self.record("Noise.Wave.init(_:)", expected: 0) { Benchmark.consume(Noise<1, Double>.Wave(Self.line)) }
        }

        @Test
        func `Noise.Wave.value(at:)`() {
            Self.record("Noise.Wave.value(at:)", expected: 0) { Benchmark.consume(Self.wave.value(at: 0.3)) }
        }

        @Test
        func `Noise.Grain.init(seed:)`() {
            Self.record("Noise.Grain.init(seed:)", expected: 0) {
                Benchmark.consume(Noise<1, Double>.Grain(seed: Self.key))
                Benchmark.consume(Noise<2, Double>.Grain(seed: Self.key))
                Benchmark.consume(Noise<3, Double>.Grain(seed: Self.key))
                Benchmark.consume(Noise<4, Double>.Grain(seed: Self.key))
            }
        }

        @Test
        func `Noise.Grain.cell(at:)`() {
            Self.record("Noise.Grain.cell(at:)", expected: 0) { Benchmark.consume(Self.grain.cell(at: Point(x: 0.3, y: 1.7))) }
        }

        @Test
        func `Noise.Grain.share(of:)`() {
            Self.record("Noise.Grain.share(of:)", expected: 0) { Benchmark.consume(Self.grain.share(of: Point(x: 0, y: 1))) }
        }

        @Test
        func `Noise.Grain.share(at:)`() {
            Self.record("Noise.Grain.share(at:)", expected: 0) { Benchmark.consume(Self.grain.share(at: Point(x: 0.3, y: 1.7))) }
        }
    }
#endif

extension Noise {
    public struct Wave {
        @usableFromInline
        internal let octaves: (Noise, Noise, Noise)
        @usableFromInline
        internal var caches: (Cache, Cache, Cache)
    }
}

extension Noise.Wave: Sendable where Scalar: Sendable {}

extension Noise.Wave where N == 1 {
    @inlinable
    public init(_ noise: Noise<1, Scalar>) {
        octaves = (
            noise,
            Noise<1, Scalar>(seed: Threefry.Key(noise.seed.first &+ 7, noise.seed.second)),
            Noise<1, Scalar>(seed: Threefry.Key(noise.seed.first &+ 13, noise.seed.second))
        )
        caches = (.init(), .init(), .init())
    }

    @inlinable
    internal func value(uncached coordinate: Scalar) -> Scalar {
        0.62 * octaves.0.value(at: Point<1, Scalar>([coordinate]))
            + 0.28 * octaves.1.value(at: Point<1, Scalar>([coordinate * 2.3 + 11.1]))
            + 0.10 * octaves.2.value(at: Point<1, Scalar>([coordinate * 5.1 + 3.3]))
    }

    @inlinable
    public mutating func value(at coordinate: Scalar) -> Scalar {
        0.62 * octaves.0.value(at: Point<1, Scalar>([coordinate]), cache: &caches.0)
            + 0.28 * octaves.1.value(at: Point<1, Scalar>([coordinate * 2.3 + 11.1]), cache: &caches.1)
            + 0.10 * octaves.2.value(at: Point<1, Scalar>([coordinate * 5.1 + 3.3]), cache: &caches.2)
    }
}

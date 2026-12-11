extension Noise {
    public struct Grain {
        public let seed: Threefry.Key

        @usableFromInline
        internal init(dimensioned seed: Threefry.Key) { self.seed = seed }
    }
}

extension Noise.Grain: Equatable {}
extension Noise.Grain: Hashable {}
extension Noise.Grain: Sendable {}

extension Noise.Grain where N == 1 {
    @inlinable
    public init(seed: Threefry.Key) { self.init(dimensioned: seed) }
}

extension Noise.Grain where N == 2 {
    @inlinable
    public init(seed: Threefry.Key) { self.init(dimensioned: seed) }
}

extension Noise.Grain where N == 3 {
    @inlinable
    public init(seed: Threefry.Key) { self.init(dimensioned: seed) }
}

extension Noise.Grain where N == 4 {
    @inlinable
    public init(seed: Threefry.Key) { self.init(dimensioned: seed) }
}

extension Noise.Grain {
    @inlinable
    public func cell(at point: Point<N, Scalar>) -> Point<N, Scalar>? {
        let corner: Vector<N, Scalar> = point.coordinates.map { $0.rounded(.down) }
        let far = Scalar(4_611_686_018_427_387_904 as UInt64)
        var axis = 0
        while axis < N {
            guard corner[Ordinal(UInt(axis))] > -far, corner[Ordinal(UInt(axis))] < far else { return nil }
            axis += 1
        }
        return Point(coordinates: corner)
    }

    @inlinable
    public func share(of cell: Point<N, Scalar>) -> Scalar {
        let corner = cell.coordinates
        var key = seed
        var block = Threefry.Block(0, 0)
        var axis = 0
        while axis < N {
            let first = UInt64(bitPattern: Noise.whole(corner[Ordinal(UInt(axis))]))
            let second = axis + 1 < N ? UInt64(bitPattern: Noise.whole(corner[Ordinal(UInt(axis + 1))])) : 0
            block = Threefry.block(key: key, counter: Threefry.Block(first, second))
            key = Threefry.Key(block.first, block.second)
            axis += 2
        }
        let units = block.units(as: Scalar.self)
        return units.first + units.second - 1
    }

    @inlinable
    public func share(at point: Point<N, Scalar>) -> Scalar {
        guard let cell = cell(at: point) else { return 0 }
        return share(of: cell)
    }
}

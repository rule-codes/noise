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
    public func cell(at point: Point<N, Scalar>) -> Point<N, Int64>? {
        var cell = InlineArray<N, Int64>(repeating: 0)
        for axis in cell.indices {
            guard let floor = Noise.whole(point.coordinates.components[axis].rounded(.down)), floor.magnitude < 1 << 62
            else { return nil }
            cell[axis] = floor
        }
        return Point(cell)
    }

    @inlinable
    public func share(of cell: Point<N, Int64>) -> Scalar {
        let corner = cell.coordinates.components
        var key = seed
        var block = Threefry.Block(0, 0)
        var axis = 0
        while axis < corner.count {
            let first = UInt64(bitPattern: corner[axis])
            let second = axis + 1 < corner.count ? UInt64(bitPattern: corner[axis + 1]) : 0
            block = Threefry.block(key: key, counter: Threefry.Block(first, second))
            key = Threefry.Key(block.first, block.second)
            axis += 2
        }
        let units = block.units(as: Scalar.self)
        return units.first + units.second - (1 as Scalar)
    }

    @inlinable
    public func share(at point: Point<N, Scalar>) -> Scalar {
        guard let cell = cell(at: point) else { return 0 }
        return share(of: cell)
    }
}

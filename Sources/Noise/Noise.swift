public struct Noise<let N: Int, Scalar: BinaryFloatingPoint> {
    public let seed: Threefry.Key

    @usableFromInline
    internal init(dimensioned seed: Threefry.Key) { self.seed = seed }
}

extension Noise: Equatable {}
extension Noise: Hashable {}
extension Noise: Sendable {}

extension Noise where N == 1 {
    @inlinable
    public init(seed: Threefry.Key) { self.init(dimensioned: seed) }

    @inlinable
    public func value(at coordinate: Scalar) -> Scalar {
        value(at: Point<1, Scalar>([coordinate]))
    }

    @inlinable
    public func value(at coordinate: Scalar, cache: inout Cache) -> Scalar {
        value(at: Point<1, Scalar>([coordinate]), cache: &cache)
    }

    @inlinable
    public func wave(at coordinate: Scalar) -> Scalar {
        Noise<1, Scalar>.Wave(self).value(uncached: coordinate)
    }
}

extension Noise where N == 2 {
    @inlinable
    public init(seed: Threefry.Key) { self.init(dimensioned: seed) }
}

extension Noise where N == 3 {
    @inlinable
    public init(seed: Threefry.Key) { self.init(dimensioned: seed) }
}

extension Noise where N == 4 {
    @inlinable
    public init(seed: Threefry.Key) { self.init(dimensioned: seed) }
}

extension Noise {

    @inlinable
    public func value(at point: Point<N, Scalar>) -> Scalar {
        value(at: point) { cell, corner in gradient(at: Self.corner(Ordinal(UInt(bitPattern: corner)), of: cell)) }
    }

    @inlinable
    public func value(at point: Point<N, Scalar>, cache: inout Cache) -> Scalar {
        value(at: point) { cell, corner in
            if corner == 0, !cache.holds(cell, of: seed) {
                cache.fill(cell, of: seed) { corner in
                    gradient(at: Self.corner(Ordinal(UInt(bitPattern: corner)), of: cell))
                }
            }
            return cache.gradients[corner]
        }
    }

    @inlinable
    @inline(__always)
    public func value(
        at point: Point<N, Scalar>,
        gradient: (_ cell: Vector<N, UInt32>, _ corner: Int) -> Vector<N, Scalar>
    ) -> Scalar {
        let coordinates = point.coordinates
        let floors: Vector<N, Scalar> = coordinates.map { $0.rounded(.down) }
        let fraction: Vector<N, Scalar> = coordinates - floors
        let cell: Vector<N, UInt32> = floors.map(Self.wrapped)
        let one: Scalar = 1
        let two: Scalar = 2
        let six: Scalar = 6
        let ten: Scalar = 10
        let fifteen: Scalar = 15
        let fade: Vector<N, Scalar> = fraction.map { $0 * $0 * $0 * ($0 * ($0 * six - fifteen) + ten) }
        var total: Scalar = 0
        var corner = 0
        while corner < 1 << N {
            let gradient = gradient(cell, corner)
            var product: Scalar = 0
            var weight: Scalar = 1
            for axis in fraction.components.indices {
                let along = fraction.components[axis]
                let share = fade.components[axis]
                let slope = gradient.components[axis]
                if (corner >> axis) & 1 == 1 {
                    product += slope * (along - one)
                    weight *= share
                } else {
                    product += slope * along
                    weight *= one - share
                }
            }
            total += weight * product
            corner += 1
        }
        let scaled = total * two / Scalar(N).squareRoot()
        return scaled.isNaN ? .nan : Swift.min(Swift.max(scaled, -1), 1)
    }

    @inlinable
    public static func corner(_ corner: Ordinal, of cell: Vector<N, UInt32>) -> Vector<N, UInt32> {
        var lattice = cell
        for axis in lattice.components.indices where (Int(bitPattern: corner) >> axis) & 1 == 1 {
            lattice.components[axis] &+= 1
        }
        return lattice
    }

    @inlinable
    public func gradient(at lattice: Vector<N, UInt32>) -> Vector<N, Scalar> {
        var counter: InlineArray<2, UInt64> = [0, 0]
        for axis in lattice.components.indices {
            counter[(axis >> 1) & 1] |= UInt64(lattice.components[axis]) << (UInt64(axis & 1) * 32)
        }
        let own = Threefry.block(key: seed, counter: Threefry.Block(counter[0], counter[1]))
        let key = Threefry.Key(own.first, own.second)
        var attempt: UInt64 = 0
        while true {
            let block = Threefry.block(key: key, counter: Threefry.Block(attempt, 0))
            let words: InlineArray<2, UInt64> = [block.first, block.second]
            let candidate = Vector<N, Scalar>(
                InlineArray { axis in
                    let bits = UInt32(truncatingIfNeeded: words[(axis >> 1) & 1] >> (UInt64(axis & 1) * 32))
                    return Self.signed(Int32(bitPattern: bits))
                }
            )
            let lengthSquared = candidate.dot(candidate)
            if lengthSquared > 0, lengthSquared <= 1 {
                let length = lengthSquared.squareRoot()
                return candidate.map { $0 / length }
            }
            attempt &+= 1
        }
    }

    @inlinable
    static func signed(_ bits: Int32) -> Scalar {
        let scale: Scalar = 2_147_483_648
        return scale.isFinite ? Scalar(bits) / scale : Scalar(bits >> 16) / 32_768
    }

    @inlinable
    static func wrapped(_ floor: Scalar) -> UInt32 {
        if let near = whole(floor) { return UInt32(truncatingIfNeeded: near) }
        let period = Scalar(4_294_967_296 as UInt64)
        guard let rest = whole(floor.truncatingRemainder(dividingBy: period)) else { return 0 }
        return UInt32(truncatingIfNeeded: rest)
    }

    @inlinable
    static func whole(_ value: Scalar) -> Int64? {
        if Scalar.self == Float.self { return Int64(exactly: unsafe unsafeBitCast(value, to: Float.self)) }
        if Scalar.self == Double.self { return Int64(exactly: unsafe unsafeBitCast(value, to: Double.self)) }
        return Int64(exactly: value)
    }
}

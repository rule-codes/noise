extension Noise {
    public struct Cache {
        @usableFromInline
        internal var seed: Threefry.Key?
        @usableFromInline
        internal var cell: Vector<N, UInt32>?
        @usableFromInline
        internal var gradients: [Vector<N, Scalar>]

        @inlinable
        public init() {
            seed = nil
            cell = nil
            gradients = []
        }
    }
}

extension Noise.Cache: Sendable where Scalar: Sendable {}

extension Noise.Cache {
    @inlinable
    internal func holds(_ cell: Vector<N, UInt32>, of seed: Threefry.Key) -> Bool {
        self.seed == seed && self.cell == cell
    }

    @inlinable
    internal mutating func fill(_ cell: Vector<N, UInt32>, of seed: Threefry.Key, _ gradient: (Int) -> Vector<N, Scalar>) {
        self.seed = seed
        self.cell = cell
        gradients.removeAll(keepingCapacity: true)
        gradients.reserveCapacity(1 << N)
        var corner = 0
        while corner < 1 << N {
            gradients.append(gradient(corner))
            corner += 1
        }
    }
}

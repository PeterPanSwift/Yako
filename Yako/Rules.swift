struct Journey {
    static let goal = 30
    static func event(_ tile: Int) -> Int {
        switch tile {
        case 3, 9, 16, 22, 27: return 2
        case 6, 13, 19, 25, 29: return -2
        default: return 0
        }
    }

    var positions: [Int]
    var turn = 0
    var round = 1
    var current: Int { positions[turn] }
    var won: Bool { current == Self.goal }

    init(count: Int) {
        positions = Array(repeating: 0, count: count)
    }

    mutating func step(_ direction: Int) {
        positions[turn] = min(Self.goal, max(0, current + direction))
    }

    mutating func next() {
        if won { return }
        turn = (turn + 1) % positions.count
        if turn == 0 { round += 1 }
    }
}

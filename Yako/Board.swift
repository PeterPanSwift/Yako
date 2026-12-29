import SwiftUI

// A beveled rhombus, projected onto the surface of the lake.
struct Stone: Shape {
    func path(in rect: CGRect) -> Path {
        let a = rect.width / 2
        let b = rect.height / 2
        var p = Path()
        p.move(to: CGPoint(x: a * 0.91, y: b * 0.09))
        p.addQuadCurve(to: CGPoint(x: a * 1.09, y: b * 0.09), control: CGPoint(x: a, y: 0))
        p.addLine(to: CGPoint(x: a * 1.91, y: b * 0.91))
        p.addQuadCurve(to: CGPoint(x: a * 1.91, y: b * 1.09), control: CGPoint(x: a * 2, y: b))
        p.addLine(to: CGPoint(x: a * 1.09, y: b * 1.91))
        p.addQuadCurve(to: CGPoint(x: a * 0.91, y: b * 1.91), control: CGPoint(x: a, y: b * 2))
        p.addLine(to: CGPoint(x: a * 0.09, y: b * 1.09))
        p.addQuadCurve(to: CGPoint(x: a * 0.09, y: b * 0.91), control: CGPoint(x: 0, y: b))
        p.closeSubpath()
        return p
    }
}

struct Tile: View {
    let index: Int
    var effect: Int { Journey.event(index) }
    var face: Color {
        if index == 0 || index == Journey.goal { return vermilion }
        if effect > 0 { return gold }
        if effect < 0 { return Color(red: 0.38, green: 0.8, blue: 0.93) }
        return ivory
    }

    var body: some View {
        ZStack {
            Stone().fill(Color.black.opacity(0.35)).offset(y: 17)
            Stone().fill(Color(red: 0.34, green: 0.17, blue: 0.13)).offset(y: 12)
            Stone().fill(Color(red: 0.7, green: 0.42, blue: 0.23)).offset(y: 8)
            Stone().fill(face)
            Stone().stroke(Color(red: 0.57, green: 0.31, blue: 0.18).opacity(0.68), lineWidth: 1.5)
                .padding(.horizontal, 8).padding(.vertical, 5)
            if index == Journey.goal {
                art(15).scaledToFit().frame(width: 84, height: 84).offset(y: -32)
            } else if effect != 0 {
                HStack(spacing: 2) {
                    art(effect > 0 ? 13 : 14).scaledToFit().frame(width: 27, height: 31)
                    Text(effect > 0 ? "+2" : "−2").font(.system(size: 13, weight: .heavy)).foregroundColor(navy)
                }
            } else {
                Text(index == 0 ? "起" : "\(index)")
                    .font(.system(size: 19, weight: .bold, design: .serif))
                    .foregroundColor(index == 0 ? ivory : Color(red: 0.44, green: 0.24, blue: 0.15))
            }
        }.frame(width: 95, height: 76)
    }
}

struct Board: View {
    let players: [Int]
    let game: Journey
    let raised: Bool
    let changing: Bool

    // Project each unit step onto one of two diagonal axes.
    func x(_ tile: Int) -> CGFloat {
        let lane = [0, 1, 2, 1, 0, -1]
        return CGFloat(lane[tile % lane.count]) * 47
    }

    func visibility(_ i: Int) -> Double {
        switch i - game.current {
        case -3...4: return 1
        case -4, 5: return 0.72
        case -5, 6: return 0.3
        default: return 0
        }
    }

    // Center the waiting tokens together along the near edge of a shared tile.
    func spread(_ j: Int) -> CGFloat {
        let group = players.indices.filter {
            $0 != game.turn && game.positions[$0] == game.positions[j]
        }
        let slot = group.firstIndex(of: j) ?? 0
        return (CGFloat(slot) - CGFloat(group.count - 1) / 2) * 28
    }

    var body: some View {
        ZStack {
            ZStack {
                ForEach(0...Journey.goal, id: \.self) { k in
                    let i = Journey.goal - k
                    if abs(i - game.current) <= 7 {
                        Tile(index: i).opacity(visibility(i)).offset(x: x(i), y: -CGFloat(i) * 38)
                    }
                }
                ForEach(0..<players.count, id: \.self) { j in
                    if j != game.turn {
                        let spot = game.positions[j]
                        art(players[j]).scaledToFit().frame(width: 27, height: 27)
                            .background(navy).clipShape(Circle())
                            .overlay(Circle().stroke(gold, lineWidth: 1))
                            .opacity(visibility(spot))
                            .offset(x: x(spot) + spread(j), y: -CGFloat(spot) * 38 + 18)
                    }
                }
            }
            .offset(x: -x(game.current), y: CGFloat(game.current) * 38)
            Ellipse().fill(navy.opacity(0.38)).frame(width: raised ? 38 : 65, height: 16)
            art(players[game.turn]).scaledToFit().frame(width: 82, height: 82)
                .shadow(color: gold.opacity(0.65), radius: 6)
                .offset(y: raised ? -80 : -38).opacity(changing ? 0 : 1)
        }
        .allowsHitTesting(false)
    }
}

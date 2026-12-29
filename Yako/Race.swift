import SwiftUI
import Foundation

struct Race: View {
    let players: [Int]
    let exit: () -> Void
    @State private var game: Journey
    @State private var die = 1
    @State private var busy = false
    @State private var raised = false
    @State private var changing = false
    @State private var menu = false
    @State private var message = ""

    init(players: [Int], exit: @escaping () -> Void) {
        self.players = players
        self.exit = exit
        _game = State(initialValue: Journey(count: players.count))
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let scale = min(w / 380, h / 700)
            ZStack {
                Board(players: players, game: game, raised: raised, changing: changing)
                    .frame(width: 380, height: 700)
                    .scaleEffect(scale)
                    .position(x: w / 2, y: h * 0.54)
                VStack(spacing: 0) {
                    header
                    Spacer()
                    controls
                }.frame(width: 380, height: 700)
                    .scaleEffect(scale)
                    .position(x: w / 2, y: h / 2)
                if menu || (game.won && !busy) {
                    Color.black.opacity(0.66)
                    dialog.position(x: w / 2, y: h / 2)
                }
            }.frame(width: w, height: h).clipped()
        }
    }

    var header: some View {
        VStack(spacing: 10) {
            HStack {
                Button { menu = true } label: {
                    Text("選單").font(.headline).frame(width: 62, height: 42)
                }.disabled(busy)
                Spacer()
                Text("第 \(game.round) 回合").font(.system(size: 20, weight: .bold, design: .serif))
                Spacer()
                Text("\(game.current)/30").font(.headline).frame(width: 62, height: 42)
            }.padding(.horizontal, 6)
            HStack(spacing: 7) {
                ForEach(0..<players.count, id: \.self) { j in
                    HStack(spacing: 4) {
                        art(players[j]).scaledToFit().frame(width: 34, height: 34)
                        if players.count == 1 {
                            Text(names[players[j]])
                        } else {
                            VStack(spacing: 0) {
                                Text("P\(j + 1)").font(.caption)
                                Text("\(game.positions[j])").font(.headline)
                            }
                        }
                    }.padding(.horizontal, 9).padding(.vertical, 4)
                        .background(game.turn == j ? vermilion : navy).cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(gold.opacity(game.turn == j ? 1 : 0.35), lineWidth: 1))
                }
            }
        }.padding(.bottom, 12).frame(width: 350)
            .background(navy.opacity(0.9)).cornerRadius(21)
            .overlay(RoundedRectangle(cornerRadius: 21).stroke(gold.opacity(0.6), lineWidth: 1))
    }

    var controls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                Dice(value: die)
                Text(message.isEmpty ? "輪到 " + names[players[game.turn]] : message)
                    .font(.system(size: 18, weight: .bold)).foregroundColor(gold)
            }.frame(width: 258, height: 62).background(navy.opacity(0.94)).cornerRadius(20)
            Button {
                guard !busy && !game.won else { return }
                busy = true
                Task { @MainActor in await roll() }
            } label: {
                ActionLabel(title: busy ? "夜行中…" : "擲骰子")
            }.disabled(busy)
        }
    }

    var dialog: some View {
        VStack(spacing: 18) {
            art(players[game.turn]).scaledToFit().frame(width: 116, height: 116)
            Text(game.won ? names[players[game.turn]] + " 抵達鳥居！" : "夜行暫停")
                .font(.title2.bold()).foregroundColor(gold)
            Text("第 \(game.round) 回合　·　玩家 \(game.turn + 1)")
            if !game.won {
                #if os(iOS)
                SoundControls()
                #endif
                Button("繼續遊戲") { menu = false }.font(.headline)
            }
            Button {
                GameAudio.shared.reset()
                game = Journey(count: players.count)
                message = ""
                menu = false
                die = 1
            } label: { ActionLabel(title: game.won ? "再玩一次" : "重新開始") }
            Button("回到選角") { GameAudio.shared.reset(); exit() }.font(.headline)
        }.padding(20).background(navy).cornerRadius(22)
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(gold, lineWidth: 1))
    }

    @MainActor private func pause(_ ms: UInt64) async {
        try? await Task.sleep(nanoseconds: ms * 1_000_000)
    }

    @MainActor private func hop(_ direction: Int) async {
        GameAudio.shared.play(.hop)
        withAnimation(.easeInOut(duration: 0.34)) { game.step(direction) }
        withAnimation(.easeOut(duration: 0.17)) { raised = true }
        await pause(170)
        withAnimation(.easeIn(duration: 0.17)) { raised = false }
        await pause(215)
    }

    @MainActor private func roll() async {
        GameAudio.shared.play(.dice)
        message = "擲骰中…"
        for _ in 0..<6 {
            die = Int.random(in: 1...6)
            await pause(75)
        }
        message = "前進 \(die) 格"
        await pause(250)
        for _ in 0..<die {
            if game.won { break }
            await hop(1)
        }
        let effect = Journey.event(game.current)
        if effect != 0 {
            GameAudio.shared.play(effect > 0 ? .bell : .flame)
            message = effect > 0 ? "提燈照路　+2" : "鬼火迷途　−2"
            await pause(620)
            for _ in 0..<abs(effect) { await hop(effect > 0 ? 1 : -1) }
        }
        await pause(380)
        if game.won {
            GameAudio.shared.play(.victory)
        } else {
            if players.count > 1 {
                message = "交換玩家"
                changing = true
                await pause(100)
                withAnimation(.easeInOut(duration: 0.65)) { game.next() }
                await pause(660)
                changing = false
            } else { game.next() }
        }
        message = ""
        busy = false
    }
}

struct Dice: View {
    let value: Int
    static let dots = [[], [4], [0,8], [0,4,8], [0,2,6,8], [0,2,4,6,8], [0,2,3,5,6,8]]
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 9).fill(ivory)
            ForEach(Self.dots[value], id: \.self) { i in
                Circle().fill(value == 1 ? vermilion : navy)
                    .frame(width: value == 1 ? 14 : 7, height: value == 1 ? 14 : 7)
                    .offset(x: CGFloat(i % 3 - 1) * 11, y: CGFloat(i / 3 - 1) * 11)
            }
        }.frame(width: 42, height: 42).accessibilityLabel("骰子 \(value) 點")
    }
}

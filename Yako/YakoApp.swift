import SwiftUI

let names = ["文福茶釜", "轆轤首", "貓又", "傘妖", "家鳴", "河童", "豆腐小僧",
             "天狗", "九尾狐", "小豆洗", "雪女", "野衾", "座敷童子"]
let gold = Color(red: 1, green: 0.81, blue: 0.47)
let ivory = Color(red: 1, green: 0.94, blue: 0.79)
let navy = Color(red: 0.025, green: 0.095, blue: 0.155)
let vermilion = Color(red: 0.77, green: 0.18, blue: 0.11)

@main struct YakoApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}

struct Root: View {
    @State private var players: [Int] = []
    @State private var help = false
    #if os(iOS)
    @State private var sound = false
    @Environment(\.scenePhase) private var phase
    #else
    private let sound = false
    #endif

    var body: some View {
        ZStack {
            navy.ignoresSafeArea()
            GeometryReader { geo in
                art(16).scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            }.ignoresSafeArea()
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                ZStack {
                    if players.isEmpty {
                        Lobby { players = $0 }
                            .frame(width: 380, height: 740)
                            .scaleEffect(min(w / 380, h / 740))
                    } else {
                        Race(players: players) { players = [] }
                    }
                    #if os(iOS)
                    if sound {
                        Color.black.opacity(0.65).ignoresSafeArea()
                        VStack(spacing: 20) {
                            Text("聲音設定").font(.title2.bold()).foregroundColor(gold)
                            SoundControls()
                            Button("完成") { sound = false }.font(.headline)
                        }
                        .padding(24).background(navy).cornerRadius(18)
                        .overlay(RoundedRectangle(cornerRadius: 18).stroke(gold, lineWidth: 1))
                    }
                    #endif
                    if help {
                        Color.black.opacity(0.65).ignoresSafeArea()
                        VStack(spacing: 14) {
                            Text("雙六玩法").font(.title.bold()).foregroundColor(gold)
                            Text("各自選一隻妖怪，同機輪流擲骰。先抵達第 30 格鳥居就獲勝，超過也算。單人挑戰用最少回合過關。")
                            HStack {
                                art(13).scaledToFit().frame(width: 36, height: 42)
                                Text("提燈照路　前進 2 格")
                            }
                            HStack {
                                art(14).scaledToFit().frame(width: 36, height: 42)
                                Text("鬼火迷途　後退 2 格")
                            }
                            Button("知道了") { help = false }.foregroundColor(gold)
                        }
                        .padding(24).frame(width: min(310, w - 20))
                        .background(navy).cornerRadius(18)
                        .overlay(RoundedRectangle(cornerRadius: 18).stroke(gold, lineWidth: 1))
                    }
                }.frame(width: w, height: h)
            }
            if players.isEmpty && !help && !sound {
                VStack {
                    HStack {
                        #if os(iOS)
                        Button { sound = true } label: {
                            Text("♫").font(.system(size: 20, weight: .bold))
                                .foregroundColor(gold).frame(width: 32, height: 32)
                                .background(navy.opacity(0.86)).clipShape(Circle())
                                .overlay(Circle().stroke(gold.opacity(0.75), lineWidth: 1))
                                .frame(width: 46, height: 46)
                        }.accessibilityLabel("聲音設定")
                        #endif
                        Spacer()
                        Button { help = true } label: {
                            Text("?").font(.system(size: 20, weight: .bold, design: .serif))
                                .foregroundColor(gold).frame(width: 32, height: 32)
                                .background(navy.opacity(0.86)).clipShape(Circle())
                                .overlay(Circle().stroke(gold.opacity(0.75), lineWidth: 1))
                                .frame(width: 46, height: 46)
                        }.accessibilityLabel("玩法")
                    }
                    Spacer()
                }.padding(.horizontal, 8)
            }
        }.foregroundColor(ivory).buttonStyle(.plain)
        #if os(iOS)
        .onAppear { GameAudio.shared.setActive(phase == .active) }
        .onChange(of: phase) { GameAudio.shared.setActive($0 == .active) }
        #endif
    }
}

struct ActionLabel: View {
    let title: String
    var body: some View {
        HStack(spacing: 16) {
            Text("✦").foregroundColor(gold)
            Text(title).font(.system(size: 22, weight: .bold, design: .serif))
            Text("✦").foregroundColor(gold)
        }
        .frame(width: 264, height: 54)
        .background(LinearGradient(colors: [Color(red: 0.94, green: 0.32, blue: 0.17), vermilion],
                                   startPoint: .top, endPoint: .bottom))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(gold, lineWidth: 2))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(gold.opacity(0.7), lineWidth: 1).padding(4))
        .shadow(color: .black.opacity(0.5), radius: 4, y: 4)
    }
}

struct Lobby: View {
    let start: ([Int]) -> Void
    @State private var count = 1
    @State private var chosen: [Int] = []
    @State private var pick = 2

    var body: some View {
        ZStack {
            HStack(spacing: 8) {
                Text("百鬼夜行").font(.system(size: 51, weight: .black, design: .serif))
                    .foregroundColor(ivory)
                Text("雙\n六").font(.system(size: 17, weight: .bold, design: .serif))
                    .frame(width: 27, height: 47).background(vermilion).cornerRadius(5)
                    .overlay(RoundedRectangle(cornerRadius: 5).stroke(gold, lineWidth: 1))
            }.shadow(color: navy, radius: 4, y: 3).position(x: 190, y: 59)

            Ellipse().fill(navy.opacity(0.75)).frame(width: 155, height: 24).position(x: 190, y: 275)
            art(pick).scaledToFit().frame(width: 174, height: 174)
                .shadow(color: gold.opacity(0.4), radius: 14)
                .position(x: 190, y: 192)
            HStack(spacing: 12) {
                Rectangle().fill(gold.opacity(0.6)).frame(width: 45, height: 1)
                Text("✦").font(.caption)
                Text(names[pick]).font(.system(size: 24, weight: .bold, design: .serif))
                Text("✦").font(.caption)
                Rectangle().fill(gold.opacity(0.6)).frame(width: 45, height: 1)
            }.foregroundColor(gold).position(x: 190, y: 306)
            HStack(spacing: 2) {
                ForEach(1..<5, id: \.self) { n in
                    Button {
                        GameAudio.shared.play(.hop)
                        count = n
                        chosen = []
                    } label: {
                        Text("\(n) 人").font(.system(size: 17, weight: .bold))
                            .foregroundColor(n == count ? navy : ivory)
                            .frame(width: 74, height: 36)
                            .background(n == count ? gold : Color.clear)
                            .cornerRadius(18)
                    }
                }
            }.padding(4).background(navy.opacity(0.92)).cornerRadius(24)
                .overlay(Capsule().stroke(gold.opacity(0.6), lineWidth: 1))
                .position(x: 190, y: 364)
            Text(count == 1 ? "選擇你的妖怪" : "玩家 \(chosen.count + 1)　選擇妖怪")
                .font(.system(size: 16, weight: .semibold)).position(x: 190, y: 417)
            ForEach(0..<13, id: \.self) { i in
                portrait(i).position(x: CGFloat(i % 5) * 69 + (i >= 10 ? 121 : 52),
                                     y: CGFloat(i / 5) * 70 + 472)
            }
            Button {
                GameAudio.shared.play(.bell)
                let team = chosen + [pick]
                if team.count == count {
                    start(team)
                } else {
                    chosen = team
                    pick = (0..<13).first { !team.contains($0) } ?? 0
                }
            } label: {
                ActionLabel(title: chosen.count + 1 == count ? "開始夜行" : "下一位玩家")
            }.position(x: 190, y: 691)
        }
    }

    func portrait(_ i: Int) -> some View {
        Button {
            GameAudio.shared.play(.hop)
            if let slot = chosen.firstIndex(of: i) {
                chosen = Array(chosen.prefix(slot))
            }
            pick = i
        } label: {
            ZStack {
                Circle().fill(i == pick ? vermilion : Color(red: 0.08, green: 0.19, blue: 0.26))
                Circle().stroke(gold.opacity(i == pick ? 1 : 0.53), lineWidth: i == pick ? 3 : 1)
                art(i).scaledToFit().frame(width: 53, height: 53)
                if let slot = chosen.firstIndex(of: i) {
                    Circle().fill(navy.opacity(0.64))
                    Text("P\(slot + 1)").font(.headline).foregroundColor(gold)
                }
            }.frame(width: 60, height: 60).contentShape(Circle())
        }.accessibilityLabel(names[i])
    }
}

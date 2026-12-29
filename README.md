<p align="center">
  <img src="Art/Y2.png" width="112" alt="Nekomata, the two-tailed cat">
</p>

# Yako · Night Parade of the Yōkai 🎲

![iOS 16+](https://img.shields.io/badge/iOS-16%2B-132E45?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-Swift-F05138?logo=swift&logoColor=white)
![1–4 local players](https://img.shields.io/badge/Players-1%E2%80%934-087E83)
![13 yōkai](https://img.shields.io/badge/Y%C5%8Dkai-13-9D3C32)
![30 spaces](https://img.shields.io/badge/Spaces-30-926218)

[English](#english) · [繁體中文](#繁體中文)

## English

Race across a moonlit lake to the torii gate in this iPhone take on **sugoroku**, a Japanese dice board game. Pick one of 13 AI-illustrated yōkai. Your character stays centered as the isometric board glides beneath each hop.

<p align="center">
  <img src="Docs/Lobby.png" width="42%" alt="Choose a character and the number of players">
  <img src="Docs/Board.png" width="42%" alt="A four-player race on the moonlit board">
</p>

### 🏮 How to play

1. Pick **1–4 players**. Each player chooses a different yōkai. Tap **下一位玩家** to pass the phone, then **開始夜行** to start.
2. Tap **擲骰子** to roll. Your yōkai hops one space per pip. A special space triggers only when you land on it, once per turn.
3. Reach or pass **space 30** to win. In solo play, try to finish in as few turns as possible. With friends, take turns on one iPhone. First to the gate wins.

| Space | What happens |
| --- | --- |
| 🏮 Lantern | Move forward 2 spaces |
| 🔥 Ghost fire | Move back 2 spaces |
| ⛩️ Torii gate | Finish immediately, even if you rolled more than you needed |

### 🎧 Music and sound

[Listen to a 17-second mix](Docs/Yako-Demo.mp3) of the original festival music, dice, hops, bells, ghost fire and victory jingle. Tap **♫** in the lobby or **選單** during a game to toggle music and effects separately. The app remembers your choices and respects Silent Mode.

### 🛠️ Run in Xcode

1. On a Mac, open [Yako.xcodeproj](Yako.xcodeproj) in Xcode. Keep the **Art**, **Audio** and **Yako** folders beside the project.
2. Select the **Yako** scheme and an iPhone simulator running **iOS 16 or later**. Press **⌘R**. No third-party dependencies are required.
3. To run on a physical iPhone, select your team under **Signing & Capabilities** and use a unique bundle identifier.

The game interface is in Traditional Chinese. The screenshots show the SwiftUI preview. The native iOS build includes audio controls.

---

## 繁體中文

### 🎲 百鬼夜行・雙六

月光下的湖面浮著一條通往鳥居的棋道。從 13 隻 AI 繪製的妖怪中選一隻，擲骰出發！妖怪每次跳一格，斜俯視立體棋盤跟著平滑移動，讓當前玩家的妖怪始終留在畫面中央。

[查看選角畫面](Docs/Lobby.png) · [查看四人對局](Docs/Board.png)

### 🏮 遊戲玩法

1. 選擇 **1～4 人**，每人挑一隻不同的妖怪。多人遊戲時，點「下一位玩家」交給下一人選角，最後點「開始夜行」。
2. 點「擲骰子」，妖怪會依照點數逐格跳躍。只有停在特殊格才會觸發效果，每回合最多觸發一次。
3. **抵達或越過第 30 格**即可過關。單人挑戰用最少回合抵達鳥居，多人則在同一支 iPhone 輪流擲骰，先到者獲勝。

| 棋格 | 效果 |
| --- | --- |
| 🏮 提燈照路 | 前進 2 格 |
| 🔥 鬼火迷途 | 後退 2 格 |
| ⛩️ 終點鳥居 | 立即過關，點數超過剩餘格數也算 |

### 🦊 十三種妖怪

文福茶釜、轆轤首、貓又、傘妖、家鳴、河童、豆腐小僧、天狗、九尾狐、小豆洗、雪女、野衾、座敷童子。

### 🎧 音樂與音效

[試聽 17 秒遊戲混音](Docs/Yako-Demo.mp3)，聽聽和風祭典配樂如何搭配擲骰聲、跳躍聲、提燈鈴聲、鬼火滑音與勝利短曲。在選角畫面點「♫」，或在對局中點「選單」，即可分別開關配樂和音效。App 會記住設定，並遵循 iPhone 的靜音模式。

### 🛠️ 用 Xcode 執行

1. 在 Mac 上用 Xcode 開啟 [Yako.xcodeproj](Yako.xcodeproj)。請保留旁邊的 **Art**、**Audio** 和 **Yako** 資料夾。
2. 選擇 **Yako** scheme 和 **iOS 16 以上**的 iPhone 模擬器，按 **⌘R** 執行。無須安裝第三方套件。
3. 若要在實機執行，請在 **Signing & Capabilities** 選擇開發團隊，並將 Bundle Identifier 改為專屬識別碼。

遊戲介面採用繁體中文。截圖取自 SwiftUI 預覽，原生 iOS 版另有聲音控制按鈕。

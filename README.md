# learnHaskell — 2026 現代 Haskell 教學系列

一套從零到打造遊戲的 Haskell 課程,以 **GHC 9.14 / GHC2024 / cabal** 為基準,
只教 2026 年 Haskell 社群的現行慣例,不教已被淘汰的思想。

## 學習路線圖

| 級別 | 目錄 | 主題 | 狀態 |
|------|------|------|------|
| 0 環境 | `00-setup/` | GHCup、cabal、HLS、ghci、格式化與 lint | ✅ |
| 1 初級 | `01-foundations/` | 型別、函式、ADT、typeclass、Text、IO、日常語法(TypeApplications/readMaybe/NonEmpty)、cabal 專案 | ✅ |
| 2 中級 | `02-intermediate/` | Functor/Applicative/Monad(以 laws 教)、惰性求值與 space leak、現代錯誤處理、測試(hspec + hedgehog)、async/STM、transformers 識讀 | ✅ |
| 3 高級 | `03-advanced/` | Phantom types/DataKinds、GADTs、type families、DerivingVia、optics(原理 + optics-core)、streaming(原理 + streamly-core)、效能調校、GHC 9.10–9.14 新語法 | ✅ |
| 4 進階 | `04-effects/` | Effect System 專章:effectful 為主、bluefin 對照、自訂 effect、選型史 | 🚧 規劃中 |
| 5 應用 | `05-games/` | **遊戲開發與 ECS**:終端 game loop → apecs ECS → 完整 2D 遊戲 | 🚧 規劃中 |
| 支線 ML | `ml/` | 從零手寫機器學習演算法:梯度下降 → 自動微分 → 神經網路 → 迷你 GPT。完成 Level 2 即可開始 | 🚧 第 0、1 章完成 |

Level 5 為遊戲開發導向:先用純 Haskell 寫終端小遊戲練 game loop 與狀態管理,
再進入 **apecs**(Haskell 主流 Entity-Component-System 函式庫)與 2D 渲染,
最終整合 effect system 打造一個完整的小型遊戲。

## 教材的寫法

每一章的 `notes/` 都用同一個骨架:先給**問題**、再給**解法**,接著是
**來龍去脈**(舊做法是什麼、當年為什麼那樣設計、出了什麼問題、新做法取代了什麼、
哪裡還會看到舊寫法)、**你會看到的錯誤訊息**(GHC 9.14.1 實際輸出與讀法)、
**ghci 實驗**、**常見誤區**、**2026 實務準則**、**習題**。
凡是講到 laws 的章節都把 laws 全文寫出來,並附一個違反 law 的反例。

## 如何使用

每一級是一個獨立的 cabal 套件,結構相同:

```
0X-level/
├── README.md      # 本級章節索引與驗收方式
├── notes/         # 教材(每章一份 markdown)
├── src/           # 可執行的範例程式
├── exercises/     # 習題骨架(把 undefined 換成你的實作)
├── answers/       # 參考解答(卡住再看!)
└── test/          # 自動測試 → 全綠即通關
```

工作流程:

```powershell
# 1. 讀 notes/ 的章節教材,搭配 ghci 實驗
cabal repl level01-foundations

# 2. 完成 exercises/ 內的習題(把 undefined 換掉)

# 3. 跑測試驗收,全綠代表本章完成
cabal test level01-foundations

# (想確認測試本身沒問題,可以用參考解答跑一次)
cabal test level01-foundations -f solutions
```

## 本課程的技術立場(2026)

**採用:** GHC2024、cabal + GHCup + HLS、`Text` 為預設字串型別、
`foldl'` 與嚴格求值習慣、total functions、`OverloadedRecordDot` + `NoFieldSelectors`、
effectful/bluefin 系 effect system、`async`/STM/ki 並行、
hspec + hedgehog 屬性測試(並介紹 falsify)、apecs ECS 遊戲架構。

**不教(已淘汰):** monad 比喻教學法(burrito)、lazy IO、`String` 為預設、
`head`/`tail` 等 partial functions 習慣、深層 transformer stack 作為架構建議、
free-monad 系 effect system(polysemy/freer)、Stack 作為主要建置工具、
`ExceptT e IO` 反模式。

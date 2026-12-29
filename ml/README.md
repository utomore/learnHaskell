# ML 支線 — 從零手寫機器學習演算法

用 Haskell 把機器學習的底層演算法自己寫一遍,從內積一路到迷你 GPT。
目的是看懂模型為什麼會動、為什麼訓練不起來,不是取代 PyTorch。

這是獨立支線,和 Level 4、5 沒有先後關係。

## 開始之前

- 完成 Level 1 與 Level 2。
- 第 7 章之前,先完成 Level 3 第 7 章(效能調校)。
- 第 9 章之前,先完成 Level 3 第 1 章(Phantom types 與 DataKinds)。
- 數學只需要加減乘除和函式的概念。導數、梯度在第 0 章從頭講。

## 章節

| 章 | 主題 | 教材 | 習題 | 狀態 |
|----|------|------|------|------|
| 0 | 向量、矩陣、數值微分 | `notes/00-vectors-and-gradients.md` | `E00Linear.hs` | ✅ |
| 1 | 線性回歸與梯度下降 | `notes/01-linear-regression.md` | `E01LinearRegression.hs` | ✅ |
| 2 | 邏輯回歸、softmax、cross-entropy | | | 🚧 規劃中 |
| 3 | 泛化與評估 | | | 🚧 規劃中 |
| 4 | 決策樹、隨機森林、boosting | | | 🚧 規劃中 |
| 5 | 非監督學習:k-means、PCA | | | 🚧 規劃中 |
| 6 | 自動微分 | | | 🚧 規劃中 |
| 7 | 神經網路:MLP、Adam、MNIST | | | 🚧 規劃中 |
| 8 | Embedding 與語言模型 | | | 🚧 規劃中 |
| 9 | Attention:字元級迷你 GPT | | | 🚧 規劃中 |
| 10 | 對照 PyTorch | | | 🚧 規劃中 |

想先懂語言模型:0 → 1 → 2 → 3 → 6 → 7 → 8 → 9,第 4、5 章之後再補。

## 使用方式

```sh
cabal repl ml-from-scratch                  # 跟著教材實驗
cabal test ml-from-scratch                  # 驗收(38 個測試全綠 = 通關)
cabal test ml-from-scratch -f solutions     # 用參考解答驗證測試
cabal run linreg                            # 第 1 章:用你寫的函式估房價
```

習題在 `exercises/`,把 `undefined` 換成實作。
**後面的章節會 import 你前面寫的模組**,所以請照順序做。

`src/ML/` 是送你的共用模組:型別(`ML.Types`)、
可重現的亂數(`ML.Random`)、練習用資料(`ML.Data`)。

## 教學立場

- 演算法自己寫,主力套件只有 `vector`。看得懂裡面在做什麼,比跑得快重要。
- 每個手推的梯度都要通過 `gradCheck`。
- 先在知道答案的假資料上驗證,再碰真實資料。
- 不用 `hasktorch`:目前版本(2026 年底)的相依範圍不支援 GHC 9.14。

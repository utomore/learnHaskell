# 第 0 章 — 向量、矩陣、數值微分

## 問題

這條支線的每個模型,從估房價到迷你 GPT,都在重複三個動作:

1. **加權相加**:把一堆數字各乘上一個權重,再加起來。
2. **一次處理很多筆**:對 200 間房子做同一件事。
3. **決定往哪裡改**:權重要調大還是調小,結果才會更好。

對應的工具是內積、矩陣、梯度。這一章把三個都寫出來,
後面每一章都直接用你寫的版本。

本章的 ghci 範例都從這裡開始:

```haskell
$ cabal repl ml-from-scratch
ghci> import Data.Vector.Unboxed qualified as U
ghci> import Exercises.E00Linear
ghci> import ML.Types
```

習題還沒寫完時,用 `cabal repl ml-from-scratch -f solutions` 會改載入參考解答,
可以先跟著看結果。

## 內積:加權相加

一間 30 坪、屋齡 10 年的房子,每坪 55 萬、每年折舊 8 萬:

```
特徵 x = [30, 10]
權重 w = [55, -8]
w · x  = 55*30 + (-8)*10 = 1570(萬元)
```

這就是內積(dot product):對應位置相乘,全部加總。

```haskell
type Vec = U.Vector Double          -- U = Data.Vector.Unboxed
```

用 `[Double]` 也寫得出來,但 list 的每一格是一個 `(:)` 節點加一個裝箱的
`Double`,合計 40 bytes,散在記憶體各處。Unboxed vector 是一整塊連續的
數字,每格 8 bytes。另一個好處和第 2 級第 5 章有關:
它裡面放不了 thunk,**求值到 WHNF 就等於每一格都算完**。

### 長度不合:別讓 `zipWith` 默默截斷

```haskell
ghci> U.sum (U.zipWith (*) (U.fromList [1,2,3]) (U.fromList [4,5 :: Double]))
14.0
```

第三個數字不見了,沒有任何警告。形狀寫錯是 ML 程式最常見的 bug,
所以 `ML.Types` 給了你 `sameLen`,長度不合就丟例外。

這裡不用 `Maybe`:長度不合是**程式寫錯**,呼叫端沒有合理的補救方式。
`fromRows` 才用 `Maybe`,因為它吃的是外部資料,資料長短不一是預期內的事。
(第 9 章會把維度放進型別,讓這種錯誤變成編譯錯誤。)

## 矩陣:很多筆資料疊在一起

一列(row)是一筆資料,一欄(column)是一種特徵:

```haskell
data Matrix = Matrix { rows :: !Int, cols :: !Int, cells :: !Vec }
```

```
        坪數  屋齡
房子 0 [ 30,  10 ]        cells = [30, 10, 50, 5, 20, 30]
房子 1 [ 50,   5 ]                 └列 0┘ └列 1┘ └列 2┘
房子 2 [ 20,  30 ]        第 i 列第 j 欄 = cells ! (i * cols + j)
```

一列接一列攤平,叫 **row-major**。因為同一列是連續的,
`row m i` 只要 `U.slice`(記下起點和長度),不必複製。
取一「欄」就得跳著拿,所以 `matMul` 會先把右邊的矩陣轉置。

### `matVec` 和 `tMatVec`

`matVec m x`:每一列各和 `x` 做內積。對房子來說就是**一次估完所有房價**。

`tMatVec m y`(數學寫成 Aᵀy)方向相反:每一列乘上 `y` 裡對應的係數,
再全部加起來。

```haskell
ghci> let Just a = fromRows [[1,2,3],[4,5,6]]
ghci> matVec a (U.fromList [1,0,-1])      -- 3 個數進,2 個數出
[-2.0,-2.0]
ghci> tMatVec a (U.fromList [1,10])       -- 2 個數進,3 個數出
[41.0,52.0,63.0]                          -- 1*[1,2,3] + 10*[4,5,6]
```

兩者由一條等式綁在一起,測試用 100 組隨機矩陣驗它:

```
(Ax) · y = x · (Aᵀy)
```

先記住這個直覺:`matVec` 把特徵送到預測,`tMatVec` 把
**預測的誤差送回特徵**。第 1 章的梯度就是它,第 6 章的反向傳播也是它。

## 梯度:往哪裡改

一個變數時,**導數**是「輸入動一點點,輸出動幾倍」。
`f(x) = x²` 在 x = 3 的導數是 6:x 增加 0.001,f 大約增加 0.006。

多個變數時,一次只動一個、其他當常數,每個變數各得到一個導數。
把它們排成向量,就是**梯度**。以 `f(x, y) = x²y + y` 為例:

```
只動 x:y 當常數,x²y 的導數是 2xy          → 2xy
只動 y:x 當常數,x²y 給 x²,y 給 1          → x² + 1
在 (3, 2):梯度 = [2*3*2, 3² + 1] = [12, 10]
```

梯度指向**上升最快**的方向。想讓損失變小,就往反方向走一小步。

## 數值微分:不會推導也能算

照定義,把變數動一點點 `h`,看輸出差多少:

```
單邊差分:(f(x+h) - f(x))   / h
中央差分:(f(x+h) - f(x-h)) / 2h
```

拿 `exp` 在 x = 1 試(正確答案是 e),下面是實際誤差:

| h | 單邊差分的誤差 | 中央差分的誤差 |
|---|---|---|
| 1e-1 | 1.4e-1 | 4.5e-3 |
| 1e-3 | 1.4e-3 | 4.5e-7 |
| 1e-5 | 1.4e-5 | **5.9e-11** |
| 1e-8 | 6.6e-9 | 6.6e-9 |
| 1e-12 | 4.3e-4 | 2.1e-4 |

兩件事值得看:

- `h` 縮小 100 倍,單邊的誤差縮小 100 倍,中央的縮小 10000 倍。
  左右對稱讓一階的誤差互相抵銷了。
- **`h` 太小反而變差。** `f(x+h)` 和 `f(x-h)` 幾乎一樣,相減之後
  有效位數所剩無幾,再除以很小的 `h`,雜訊就被放大。

所以習題用中央差分,`h` 取 `1e-5 * max 1 (abs x)`。

### 那為什麼還要自己推導梯度?

數值微分每個變數要算兩次 `f`。3 個權重要 6 次,沒問題;
第 7 章的網路有十萬個權重,走一步就要把整個模型算二十萬次。

它真正的用途是**驗算**。`gradCheck` 比較你推導的梯度 a 和數值梯度 n:

```
相對誤差 = ‖a - n‖ / (‖a‖ + ‖n‖)
```

```haskell
ghci> let f v = let { x = v U.! 0; y = v U.! 1 } in x*x*y + y
ghci> let p = U.fromList [3, 2]
ghci> numGrad f p
[12.000000000078613,9.999999999976694]
ghci> gradCheck f (\v -> let { x = v U.! 0; y = v U.! 1 } in U.fromList [2*x*y, x*x + 1]) p
2.6245828282875232e-12                    -- 推對了
ghci> gradCheck f (\v -> let { x = v U.! 0; y = v U.! 1 } in U.fromList [x*y, x*x + 1]) p
0.21992197567599867                       -- 漏了係數 2
```

梯度推錯時,程式不會當掉,訓練甚至還會進步,只是比較慢、比較差。
這種 bug 用眼睛看不出來,所以之後每推一個梯度,都先過 `gradCheck`。

## 來龍去脈

- **`[[Double]]` → 連續陣列。** 很多 Haskell 教學用 list of lists 寫矩陣,
  因為 pattern matching 漂亮。代價是每個數字都裝箱、取第 i 格要從頭走,
  而且型別不保證每列一樣長。數值程式的現行做法是 `vector` 或 `massiv`。
- **BLAS。** 內積、`addScaled`、矩陣乘法這幾個動作,1979 年起就有標準介面
  BLAS(`addScaled` 在那裡叫 `axpy`:a·x plus y)。NumPy 和 PyTorch 在 CPU 上
  做矩陣乘法,底下通常就是某個 BLAS 實作。Haskell 可以透過 `hmatrix` 呼叫它,
  這裡不用,因為目的是看懂裡面在做什麼。
- **row-major 還是 column-major。** BLAS 出身 Fortran,慣例是 column-major;
  C 與 NumPy 預設是 row-major。讀別人的程式時,先確認是哪一種。

## 你會看到的錯誤訊息

**把 list 當向量傳**(最常見):

```
<interactive>:8:5: error: [GHC-83865]
    • Couldn't match type: [a0]
                     with: U.Vector Double
      Expected: Vec
        Actual: [a0]
    • In the first argument of ‘dot’, namely ‘[1, 2, 3]’
```

讀法:`Expected` 是函式要的,`Actual` 是你給的。包一層 `U.fromList` 就好。

**長度不合**(執行期):

```
*** Exception: dot:長度不合,左邊 3、右邊 2

HasCallStack backtrace:
  error, called at src/ML/Types.hs:31:7 in ...
  sameLen, called at answers/Exercises/E00Linear.hs:21:11 in ...
```

讀法:第一行告訴你是哪個函式、兩邊各多長。backtrace 停在 `dot` 裡面,
是因為 `dot` 自己沒寫 `HasCallStack`;想知道**誰**呼叫了 `dot`,
在它的型別前面加上 `HasCallStack =>` 就會多一行。

## ghci 實驗

```haskell
ghci> 0.1 + 0.2 == (0.3 :: Double)
False                                     -- 浮點數不要用 == 比
ghci> let Just a = fromRows [[1,2,3],[4,5,6]]
ghci> row a 1
[4.0,5.0,6.0]
ghci> transpose a
Matrix {rows = 3, cols = 2, cells = [1.0,4.0,2.0,5.0,3.0,6.0]}
```

(`let Just a = ...` 會有 incomplete pattern 警告。在 ghci 實驗沒關係,
程式碼裡請用 `case`。)

## 常見誤區

- **用 `==` 比浮點數。** 運算順序不同,最後幾位就不同。比「差距夠不夠小」。
- **以為 `h` 越小越準。** 看上面的表:1e-12 比 1e-5 差了六個數量級以上。
- **在 `gradCheck` 裡用單邊差分。** 誤差約 1e-5,小的推導錯誤會被蓋掉。
- **真的建出轉置矩陣再乘。** `tMatVec` 不需要,那只是多配置一份記憶體。

## 實務準則

1. 數值資料放 unboxed vector,list 只用在小量、結構性的東西。
2. 形狀錯誤要立刻停下來,並說出是哪個函式。
3. 手推的梯度,先過 `gradCheck` 再拿去訓練。

## 習題

`exercises/Exercises/E00Linear.hs` —— 十個函式,由上往下寫即可,
後面的會用到前面的。第 1 章會 import 這個模組,所以先讓
`cabal test ml-from-scratch` 裡 E00 開頭的測試全綠。

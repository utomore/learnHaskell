-- | 第 0 章習題:向量、矩陣、數值微分(參考解答)
module Exercises.E00Linear
  ( dot
  , addScaled
  , fromRows
  , row
  , matVec
  , tMatVec
  , transpose
  , matMul
  , numGrad
  , gradCheck
  ) where

import Data.Vector.Unboxed qualified as U
import ML.Types (Matrix (..), Vec, sameLen)

-- | 內積:對應位置相乘再加總。
-- 少了 sameLen,zipWith 會默默截斷到較短的那一邊。
dot :: Vec -> Vec -> Double
dot x y = sameLen "dot" (U.length x) (U.length y) $ U.sum (U.zipWith (*) x y)

-- | addScaled a x y = a * x + y。梯度下降的每一步都是它。
addScaled :: Double -> Vec -> Vec -> Vec
addScaled a x y =
  sameLen "addScaled" (U.length x) (U.length y) $
    U.zipWith (\xi yi -> a * xi + yi) x y

-- | 從一列一列的 list 建矩陣。沒有資料或每列長度不一,回 Nothing。
fromRows :: [[Double]] -> Maybe Matrix
fromRows rs = case rs of
  r : _
    | not (null r)
    , all ((== length r) . length) rs ->
        Just Matrix {rows = length rs, cols = length r, cells = U.fromList (concat rs)}
  _ -> Nothing

-- | 取第 i 列(從 0 起算)。slice 只記起點和長度,不複製資料。
row :: Matrix -> Int -> Vec
row m i = U.slice (i * m.cols) m.cols m.cells

-- | 矩陣乘向量:每一列和 x 做內積。
matVec :: Matrix -> Vec -> Vec
matVec m x =
  sameLen "matVec" m.cols (U.length x) $
    U.generate m.rows (\i -> dot (row m i) x)

-- | 轉置後乘向量(Aᵀ y),但不真的建出轉置矩陣:
-- 結果就是「各列乘上 y 的對應係數,再全部加起來」。
tMatVec :: Matrix -> Vec -> Vec
tMatVec m y =
  sameLen "tMatVec" m.rows (U.length y) $
    foldl' (\acc i -> addScaled (y U.! i) (row m i) acc) (U.replicate m.cols 0) [0 .. m.rows - 1]

-- | 轉置:第 i 列第 j 欄搬到第 j 列第 i 欄。
transpose :: Matrix -> Matrix
transpose m =
  Matrix {rows = m.cols, cols = m.rows, cells = U.generate (m.rows * m.cols) pick}
  where
    pick k = let (j, i) = k `quotRem` m.rows in m.cells U.! (i * m.cols + j)

-- | 矩陣乘法:結果的 (i, j) 是 a 的第 i 列和 b 的第 j 欄的內積。
-- 先轉置 b,讓「欄」也變成連續的一段。
matMul :: Matrix -> Matrix -> Matrix
matMul a b =
  sameLen "matMul" a.cols b.rows $
    Matrix {rows = a.rows, cols = b.cols, cells = U.generate (a.rows * b.cols) cell}
  where
    bt = transpose b
    cell k = let (i, j) = k `quotRem` b.cols in dot (row a i) (row bt j)

-- | 數值梯度(中央差分):一次只動一個變數,看 f 變多少。
numGrad :: (Vec -> Double) -> Vec -> Vec
numGrad f x = U.imap slope x
  where
    slope i xi =
      let h = 1e-5 * max 1 (abs xi)
          at v = f (x U.// [(i, v)])
       in (at (xi + h) - at (xi - h)) / (2 * h)

-- | 你推導的梯度和數值梯度差多少(相對誤差)。
-- 0 代表完全一致;小於 1e-6 通常就是推對了。
gradCheck :: (Vec -> Double) -> (Vec -> Vec) -> Vec -> Double
gradCheck f g x
  | size == 0 = 0
  | otherwise = norm (addScaled (-1) numeric analytic) / size
  where
    analytic = g x
    numeric = numGrad f x
    size = norm analytic + norm numeric
    norm v = sqrt (dot v v)

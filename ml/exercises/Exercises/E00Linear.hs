-- | 第 0 章習題:向量、矩陣、數值微分
--
-- 把 undefined 換成實作 → cabal test ml-from-scratch
-- 第 1 章會直接用到你在這裡寫的函式,所以先讓這一章全綠。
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

-- | 內積:對應位置相乘再加總。長度不合要丟例外(用 sameLen "dot")。
-- 提示:U.zipWith、U.sum。
dot :: Vec -> Vec -> Double
dot = undefined

-- | addScaled a x y = a * x + y。梯度下降的每一步都是它。
-- 長度不合要丟例外(用 sameLen "addScaled")。
addScaled :: Double -> Vec -> Vec -> Vec
addScaled = undefined

-- | 從一列一列的 list 建矩陣。沒有資料或每列長度不一,回 Nothing。
fromRows :: [[Double]] -> Maybe Matrix
fromRows = undefined

-- | 取第 i 列(從 0 起算)。
-- 提示:U.slice 起點 長度 向量。它不複製資料。
row :: Matrix -> Int -> Vec
row = undefined

-- | 矩陣乘向量:每一列和 x 做內積。欄數不合要丟例外(用 sameLen "matVec")。
-- 提示:U.generate 長度 (\i -> 第 i 格的值)。
matVec :: Matrix -> Vec -> Vec
matVec = undefined

-- | 轉置後乘向量(Aᵀ y),但不要真的建出轉置矩陣。
-- 列數不合要丟例外(用 sameLen "tMatVec")。
-- 提示:結果是「各列乘上 y 的對應係數,再全部加起來」→ foldl' + addScaled。
tMatVec :: Matrix -> Vec -> Vec
tMatVec = undefined

-- | 轉置:第 i 列第 j 欄搬到第 j 列第 i 欄。
-- 提示:U.generate + quotRem,把一維位置換算回 (列, 欄)。
transpose :: Matrix -> Matrix
transpose = undefined

-- | 矩陣乘法:結果的 (i, j) 是 a 的第 i 列和 b 的第 j 欄的內積。
-- a 的欄數和 b 的列數不合要丟例外(用 sameLen "matMul")。
-- 提示:先轉置 b,它的「欄」就變成可以用 row 取出的「列」。
matMul :: Matrix -> Matrix -> Matrix
matMul = undefined

-- | 數值梯度(中央差分):第 i 格 = (f(x 的第 i 格 + h) - f(x 的第 i 格 - h)) / 2h。
-- 提示:U.imap;x U.// [(i, v)] 會回傳只改掉第 i 格的新向量。
-- h 用 1e-5 * max 1 (abs xi)。
numGrad :: (Vec -> Double) -> Vec -> Vec
numGrad = undefined

-- | 你推導的梯度 a 和數值梯度 n 差多少:‖a - n‖ / (‖a‖ + ‖n‖)。
-- 兩者都是零向量時回 0(不要除以零)。
gradCheck :: (Vec -> Double) -> (Vec -> Vec) -> Vec -> Double
gradCheck = undefined

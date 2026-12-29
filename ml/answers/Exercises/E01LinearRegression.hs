-- | 第 1 章習題:線性回歸與梯度下降(參考解答)
module Exercises.E01LinearRegression
  ( fitLine
  , addBias
  , mse
  , mseGrad
  , descend
  , Scaler (..)
  , fitScaler
  , applyScaler
  , sgdEpoch
  ) where

import Data.Vector.Unboxed qualified as U
import Exercises.E00Linear
import ML.Types (Matrix (..), Vec, sameLen)

-- | 每一格都一樣(空向量也算)。
-- 不能改用「變異數 == 0」判斷:三個 0.1 的平均是 0.10000000000000002,
-- 算出來的變異數很小,但不是 0。
allSame :: Vec -> Bool
allSame v = U.all (== U.head v) v

-- | 單一特徵的最佳直線 (斜率, 截距),用公式直接算。
-- 少於一筆資料,或 x 全部相同(直線是垂直的),回 Nothing。
fitLine :: Vec -> Vec -> Maybe (Double, Double)
fitLine x y
  | allSame x = Nothing
  | otherwise = Just (slope, meanY - slope * meanX)
  where
    n = fromIntegral (U.length x)
    meanX = U.sum x / n
    meanY = U.sum y / n
    dx = U.map (subtract meanX) x
    dy = U.map (subtract meanY) y
    varX = dot dx dx
    slope = dot dx dy / varX

-- | 在最前面補一欄 1,讓截距變成普通的權重 w₀。
addBias :: Matrix -> Matrix
addBias m =
  Matrix
    { rows = m.rows
    , cols = m.cols + 1
    , cells = U.concat [U.cons 1 (row m i) | i <- [0 .. m.rows - 1]]
    }

-- | 殘差 Xw - y:每一筆猜得多高或多低。
residual :: Matrix -> Vec -> Vec -> Vec
residual x y w = addScaled (-1) y (matVec x w)

-- | 均方誤差。
mse :: Matrix -> Vec -> Vec -> Double
mse x y w = dot r r / fromIntegral x.rows
  where
    r = residual x y w

-- | 均方誤差對 w 的梯度:(2/n) Xᵀ(Xw - y)。
mseGrad :: Matrix -> Vec -> Vec -> Vec
mseGrad x y w = U.map (* (2 / fromIntegral x.rows)) (tMatVec x (residual x y w))

-- | 走 n 步梯度下降。每一步都求值到 WHNF,對 unboxed vector 就是全算完。
descend :: Int -> Double -> (Vec -> Vec) -> Vec -> Vec
descend n rate grad = go n
  where
    go k !w
      | k <= 0 = w
      | otherwise = go (k - 1) (addScaled (-rate) (grad w) w)

-- | 每一欄的平均與標準差。
data Scaler = Scaler
  { means :: !Vec
  , stds  :: !Vec
  }
  deriving stock (Eq, Show)

-- | 從資料學出每一欄的平均與標準差。
-- 每筆都一樣的欄,標準差記成 1,避免之後除以零(或除以捨入誤差)。
fitScaler :: Matrix -> Scaler
fitScaler m = Scaler {means = U.map fst stats, stds = U.map snd stats}
  where
    n = fromIntegral m.rows
    columns = transpose m
    stats = U.generate m.cols (stat . row columns)
    stat c =
      let mean = U.sum c / n
          std = sqrt (U.sum (U.map (\v -> (v - mean) ^ (2 :: Int)) c) / n)
       in (mean, if allSame c then 1 else std)

-- | 用學到的平均與標準差,把每一欄變成平均 0、標準差 1。
applyScaler :: Scaler -> Matrix -> Matrix
applyScaler s m =
  sameLen "applyScaler" (U.length s.means) m.cols $
    Matrix {rows = m.rows, cols = m.cols, cells = U.imap scale m.cells}
  where
    scale k v = let j = k `rem` m.cols in (v - s.means U.! j) / s.stds U.! j

-- | 掃過所有小批次一輪,每批各走一步。
sgdEpoch :: Double -> [(Matrix, Vec)] -> Vec -> Vec
sgdEpoch rate batches w0 = foldl' step w0 batches
  where
    step w (x, y) = addScaled (-rate) (mseGrad x y w) w

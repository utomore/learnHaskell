-- | 練習用的資料集。送你,直接用。
module ML.Data
  ( houses
  , trueWeights
  , miniBatches
  ) where

import Data.Vector.Unboxed qualified as U
import Data.Word (Word64)
import ML.Random (gaussians, shuffle, uniforms)
import ML.Types (Matrix (..), Vec)

-- | 造假資料時用的真正答案:[底價, 每坪, 每年屋齡](萬元)。
-- 真實世界不會有這個東西;有它才能檢查訓練結果對不對。
trueWeights :: Vec
trueWeights = U.fromList [300, 55, -8]

-- | 200 間假造的房子。特徵:坪數(10–60)、屋齡(0–40 年);
-- 目標:總價(萬元),加上標準差 50 萬的雜訊。
houses :: (Matrix, Vec)
houses = (Matrix {rows = n, cols = 2, cells = U.fromList (concat features)}, U.fromList prices)
  where
    n = 200
    areas = take n [10 + 50 * u | u <- uniforms 1]
    ages = take n [40 * u | u <- uniforms 2]
    features = zipWith (\area age -> [area, age]) areas ages
    prices = zipWith3 price areas ages (gaussians 3)
    price area age noise = 300 + 55 * area - 8 * age + 50 * noise

-- | 洗牌後切成每批最多 size 列。最後一批可能比較小。
miniBatches :: Word64 -> Int -> Matrix -> Vec -> [(Matrix, Vec)]
miniBatches seed size m y = map pick (chunks (shuffle seed [0 .. m.rows - 1]))
  where
    step = max 1 size
    chunks [] = []
    chunks is = let (now, later) = splitAt step is in now : chunks later
    pick is =
      ( Matrix
          { rows = length is
          , cols = m.cols
          , cells = U.concat [U.slice (i * m.cols) m.cols m.cells | i <- is]
          }
      , U.fromList [y U.! i | i <- is]
      )

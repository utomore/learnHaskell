-- | 第 1 章習題:線性回歸與梯度下降
--
-- 把 undefined 換成實作 → cabal test ml-from-scratch
-- 這一章建立在你自己寫的 E00Linear 上,先讓第 0 章全綠再開始。
-- 全綠之後跑 cabal run linreg,看你寫的模型學會估房價。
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

-- | 單一特徵的最佳直線 (斜率, 截距),用公式直接算:
--   斜率 = Σ(x - x̄)(y - ȳ) / Σ(x - x̄)²,截距 = ȳ - 斜率 * x̄
-- 沒有資料,或 x 全部相同,回 Nothing。
-- 小心:不能用「分母 == 0」判斷 x 全部相同,原因見教材的「捨入誤差」。
fitLine :: Vec -> Vec -> Maybe (Double, Double)
fitLine = undefined

-- | 在最前面補一欄 1,讓截距變成普通的權重 w₀。
-- 提示:U.cons、U.concat,加上第 0 章的 row。
addBias :: Matrix -> Matrix
addBias = undefined

-- | 均方誤差:(1/n) Σ (預測 - 答案)²。參數順序:x y w。
mse :: Matrix -> Vec -> Vec -> Double
mse = undefined

-- | 均方誤差對 w 的梯度:(2/n) Xᵀ(Xw - y)。參數順序:x y w。
-- 提示:寫完用 gradCheck (mse x y) (mseGrad x y) w 檢查自己。
mseGrad :: Matrix -> Vec -> Vec -> Vec
mseGrad = undefined

-- | descend 步數 學習率 梯度函式 起點。每一步:w ← w - 學習率 * 梯度(w)。
-- 測試會走二十萬步,而且 stack 只給 1 MB:w 要每一步都算完(第 2 級第 5 章),
-- iterate step w !! n 會堆出二十萬層 thunk 然後 stack overflow。
descend :: Int -> Double -> (Vec -> Vec) -> Vec -> Vec
descend = undefined

-- | 每一欄的平均與標準差。(型別送你)
data Scaler = Scaler
  { means :: !Vec
  , stds  :: !Vec
  }
  deriving stock (Eq, Show)

-- | 從資料學出每一欄的平均與標準差(除以 n,不是 n - 1)。
-- 每筆都一樣的欄,標準差記成 1。同樣不能用「標準差 == 0」判斷。
-- 提示:transpose 之後,每一欄就是一個 row。
fitScaler :: Matrix -> Scaler
fitScaler = undefined

-- | 用學到的平均與標準差轉換每一格:(v - 平均) / 標準差。
-- 欄數不合要丟例外(用 sameLen "applyScaler")。提示:U.imap,第 k 格屬於第 (k `rem` cols) 欄。
applyScaler :: Scaler -> Matrix -> Matrix
applyScaler = undefined

-- | 掃過所有小批次一輪,每批各走一步梯度下降。
-- 提示:foldl',狀態是 w。
sgdEpoch :: Double -> [(Matrix, Vec)] -> Vec -> Vec
sgdEpoch = undefined

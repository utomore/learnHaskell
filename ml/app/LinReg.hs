-- | 第 1 章的實驗:用你寫的函式估房價。
--
-- > cabal run linreg
module Main (main) where

import Data.Vector.Unboxed qualified as U
import Exercises.E00Linear
import Exercises.E01LinearRegression
import GHC.IO.Encoding (setLocaleEncoding, utf8)
import ML.Data (houses, miniBatches, trueWeights)
import ML.Types (Matrix (..), Vec)
import Numeric (showFFloat)
import System.IO (hSetEncoding, stdout)

-- 太大的數字用科學記號,發散時才看得懂
num :: Double -> String
num v
  | isNaN v || isInfinite v || abs v >= 1e7 = show v
  | otherwise = showFFloat (Just 1) v ""

vec :: Vec -> String
vec = unwords . map num . U.toList

-- | 在第 0、1、10、100、1000 步各看一次損失。
report :: Matrix -> Vec -> Double -> IO ()
report x y rate = putStrLn (unwords (("  學習率 " <> show rate <> ":") : map loss [0, 1, 10, 100, 1000]))
  where
    loss n = num (mse x y (descend n rate (mseGrad x y) (U.replicate x.cols 0)))

main :: IO ()
main = do
  setLocaleEncoding utf8
  hSetEncoding stdout utf8
  let (raw, prices) = houses
      unscaled = addBias raw
      scaler = fitScaler raw
      x = addBias (applyScaler scaler raw)
      start = U.replicate x.cols 0
      original w =
        let slopes = U.zipWith (/) (U.drop 1 w) scaler.stds
         in U.cons (w U.! 0 - dot slopes scaler.means) slopes

  putStrLn "均方誤差(第 0、1、10、100、1000 步)"
  putStrLn "沒有標準化:"
  mapM_ (report unscaled prices) [0.1, 0.001, 0.0001]
  putStrLn "標準化之後:"
  mapM_ (report x prices) [1.1, 0.1, 0.01]

  let full = descend 200 0.1 (mseGrad x prices) start
      epoch w seed = sgdEpoch 0.02 (miniBatches seed 16 x prices) w
      sgd = foldl' epoch start [1 .. 30]
  putStrLn "學到的權重 [底價, 每坪, 每年屋齡](萬元)"
  putStrLn ("  真正答案:     " <> vec trueWeights)
  putStrLn ("  整批 200 步: " <> vec (original full))
  putStrLn ("  SGD 30 輪:   " <> vec (original sgd))

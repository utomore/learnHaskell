-- | ML 支線習題驗收測試。
--
-- > cabal test ml-from-scratch
-- > cabal test ml-from-scratch -f solutions
module Main (main) where

import Control.Exception (ErrorCall (..), evaluate)
import Data.List (isInfixOf)
import Data.Vector.Unboxed qualified as U
import Exercises.E00Linear
import Exercises.E01LinearRegression
import GHC.IO.Encoding (setLocaleEncoding, utf8)
import Hedgehog (Gen, PropertyT, annotateShow, assert, forAll)
import Hedgehog.Gen qualified as Gen
import Hedgehog.Range qualified as Range
import ML.Data (houses, miniBatches, trueWeights)
import ML.Types (Matrix (..), Vec)
import System.IO (hSetEncoding, stderr, stdout)
import Test.Hspec
import Test.Hspec.Hedgehog (hedgehog)

main :: IO ()
main = do
  -- Windows 的預設編碼不是 UTF-8,原因見 02-intermediate/test/Main.hs
  setLocaleEncoding utf8
  hSetEncoding stdout utf8
  hSetEncoding stderr utf8
  hspec spec

-- 浮點數不能用 == 比:運算順序不同,最後幾位就不同。
closeTo :: Double -> Double -> Double -> Bool
closeTo tol a b = abs (a - b) <= tol * maximum [1, abs a, abs b]

closeVec :: Double -> Vec -> Vec -> Bool
closeVec tol a b = U.length a == U.length b && U.and (U.zipWith (closeTo tol) a b)

shouldBeNear :: HasCallStack => Double -> Double -> Expectation
shouldBeNear a b = a `shouldSatisfy` closeTo 1e-9 b

shouldBeNearV :: HasCallStack => Vec -> [Double] -> Expectation
shouldBeNearV a b = a `shouldSatisfy` closeVec 1e-9 (U.fromList b)

-- | 例外訊息要指出是哪個函式。undefined 也是 ErrorCall,所以要看內容。
complainsAbout :: String -> Selector ErrorCall
complainsAbout name (ErrorCall msg) = name `isInfixOf` msg

genVec :: Int -> Gen Vec
genVec n = U.fromList <$> Gen.list (Range.singleton n) (Gen.double (Range.linearFrac (-10) 10))

genMatrix :: Int -> Int -> Gen Matrix
genMatrix r c = Matrix r c <$> genVec (r * c)

genSize :: PropertyT IO Int
genSize = forAll (Gen.int (Range.linear 1 6))

a23 :: Matrix
a23 = Matrix 2 3 (U.fromList [1, 2, 3, 4, 5, 6])

spec :: Spec
spec = do
  describe "E00 向量與矩陣" $ do
    it "dot:1*4 + 2*5 + 3*6" $
      dot (U.fromList [1, 2, 3]) (U.fromList [4, 5, 6]) `shouldBeNear` 32
    it "dot:長度不合要丟例外,不能默默截斷" $
      evaluate (dot (U.fromList [1, 2, 3]) (U.fromList [1, 2])) `shouldThrow` complainsAbout "dot"
    it "addScaled:a * x + y" $
      addScaled 2 (U.fromList [1, 2]) (U.fromList [10, 20]) `shouldBeNearV` [12, 24]
    it "addScaled:長度不合要丟例外" $
      evaluate (addScaled 1 (U.fromList [1]) (U.fromList [1, 2])) `shouldThrow` complainsAbout "addScaled"
    it "fromRows:2 列 3 欄" $ fromRows [[1, 2, 3], [4, 5, 6]] `shouldBe` Just a23
    it "fromRows:每列長度不一 → Nothing" $ fromRows [[1, 2], [3]] `shouldBe` Nothing
    it "fromRows:沒有資料 → Nothing" $ (fromRows [], fromRows [[]]) `shouldBe` (Nothing, Nothing)
    it "row:取第 1 列" $ row a23 1 `shouldBe` U.fromList [4, 5, 6]
    it "matVec:每列和 x 內積" $ matVec a23 (U.fromList [1, 0, -1]) `shouldBeNearV` [-2, -2]
    it "matVec:欄數不合要丟例外" $
      evaluate (matVec a23 (U.fromList [1, 2])) `shouldThrow` complainsAbout "matVec"
    it "tMatVec:各列加權相加" $ tMatVec a23 (U.fromList [1, 10]) `shouldBeNearV` [41, 52, 63]
    it "tMatVec:列數不合要丟例外" $
      evaluate (tMatVec a23 (U.fromList [1, 2, 3])) `shouldThrow` complainsAbout "tMatVec"
    it "transpose:2x3 → 3x2" $ transpose a23 `shouldBe` Matrix 3 2 (U.fromList [1, 4, 2, 5, 3, 6])
    it "matMul:2x3 乘 3x2" $
      matMul a23 (transpose a23) `shouldBe` Matrix 2 2 (U.fromList [14, 32, 32, 77])
    it "matMul:中間維度不合要丟例外" $
      evaluate (matMul a23 a23) `shouldThrow` complainsAbout "matMul"
    it "property:(Ax)·y = x·(Aᵀy)" $ hedgehog $ do
      (r, c) <- (,) <$> genSize <*> genSize
      m <- forAll (genMatrix r c)
      x <- forAll (genVec c)
      y <- forAll (genVec r)
      assert (closeTo 1e-9 (dot (matVec m x) y) (dot x (tMatVec m y)))
    it "property:(AB)ᵀ = BᵀAᵀ" $ hedgehog $ do
      (r, k, c) <- (,,) <$> genSize <*> genSize <*> genSize
      a <- forAll (genMatrix r k)
      b <- forAll (genMatrix k c)
      let left = transpose (matMul a b)
          right = matMul (transpose b) (transpose a)
      assert ((left.rows, left.cols) == (right.rows, right.cols))
      assert (closeVec 1e-9 left.cells right.cells)

  describe "E00 數值微分" $ do
    -- f(x, y) = x²y + y,梯度是 (2xy, x² + 1)
    let f v = let (x, y) = (v U.! 0, v U.! 1) in x * x * y + y
        right v = let (x, y) = (v U.! 0, v U.! 1) in U.fromList [2 * x * y, x * x + 1]
        wrong v = let (x, y) = (v U.! 0, v U.! 1) in U.fromList [x * y, x * x + 1]
        p = U.fromList [3, 2]
    it "numGrad:x²y + y 在 (3, 2)" $
      numGrad f p `shouldSatisfy` closeVec 1e-6 (U.fromList [12, 10])
    it "gradCheck:推對了,誤差極小" $ gradCheck f right p `shouldSatisfy` (< 1e-6)
    it "gradCheck:漏掉係數 2,抓得出來" $ gradCheck f wrong p `shouldSatisfy` (> 0.1)
    it "gradCheck:梯度全為 0 時不會除以零" $
      gradCheck (const 5) (U.map (const 0)) p `shouldBe` 0

  describe "E01 模型與損失" $ do
    let line = U.fromList [1, 2, 3, 4]
        onLine = U.map (\v -> 3 * v - 2) line
    it "fitLine:y = 3x - 2" $
      fitLine line onLine `shouldSatisfy` \case
        Just (slope, intercept) -> closeTo 1e-9 3 slope && closeTo 1e-9 (-2) intercept
        Nothing -> False
    it "fitLine:x 全部相同 → Nothing" $
      fitLine (U.fromList [2, 2, 2]) (U.fromList [1, 2, 3]) `shouldBe` Nothing
    it "fitLine:x 全部是 0.1(平均有捨入誤差)→ Nothing" $
      fitLine (U.replicate 3 0.1) (U.fromList [1, 2, 4]) `shouldBe` Nothing
    it "fitLine:沒有資料 → Nothing" $ fitLine U.empty U.empty `shouldBe` Nothing
    it "addBias:最前面多一欄 1" $
      addBias a23 `shouldBe` Matrix 2 4 (U.fromList [1, 1, 2, 3, 1, 4, 5, 6])
    it "mse:預測 [6, 15],答案 [5, 13]" $
      mse a23 (U.fromList [5, 13]) (U.fromList [1, 1, 1]) `shouldBeNear` 2.5
    it "mse:完全命中時為 0" $
      mse a23 (U.fromList [6, 15]) (U.fromList [1, 1, 1]) `shouldBeNear` 0
    it "property:mseGrad 通過 gradCheck" $ hedgehog $ do
      (r, c) <- (,) <$> genSize <*> genSize
      x <- forAll (genMatrix r c)
      y <- forAll (genVec r)
      w <- forAll (genVec c)
      -- 梯度接近 0 時相對誤差沒有意義,所以改看絕對誤差
      let analytic = mseGrad x y w
          numeric = numGrad (mse x y) w
      annotateShow (analytic, numeric)
      assert (closeVec 1e-4 analytic numeric)

  describe "E01 訓練" $ do
    let (raw, prices) = houses
        scaler = fitScaler raw
        x = addBias (applyScaler scaler raw)
        start = U.replicate 3 0
        -- 把標準化空間的權重換算回原本的單位(萬元/坪、萬元/年)
        original w =
          let slopes = U.zipWith (/) (U.drop 1 w) scaler.stds
           in U.cons (w U.! 0 - dot slopes scaler.means) slopes
        nearTruth w = U.and (U.zipWith3 (\tol a b -> abs (a - b) < tol) (U.fromList [30, 1, 1]) (original w) trueWeights)
    it "descend:0 步原地不動" $ descend 0 0.1 (U.map (* 2)) (U.fromList [5]) `shouldBe` U.fromList [5]
    it "descend:一步 w - rate * grad" $
      descend 1 0.1 (U.map (* 2)) (U.fromList [5]) `shouldBeNearV` [4]
    it "descend:(w - 3)² 走到谷底" $
      descend 200 0.1 (U.map (\w -> 2 * (w - 3))) (U.fromList [0]) `shouldBeNearV` [3]
    it "descend:二十萬步不堆 thunk" $
      descend 200_000 0.001 (U.map (\w -> 2 * (w - 3))) (U.fromList [0]) `shouldBeNearV` [3]
    it "fitScaler:轉換後每欄平均 0、標準差 1" $ do
      let again = fitScaler (applyScaler scaler raw)
      again.means `shouldBeNearV` [0, 0]
      again.stds `shouldBeNearV` [1, 1]
    it "fitScaler:每筆都一樣的欄不會變成 NaN" $ do
      let m = Matrix 2 2 (U.fromList [7, 1, 7, 3])
      applyScaler (fitScaler m) m `shouldBe` Matrix 2 2 (U.fromList [0, -1, 0, 1])
    it "fitScaler:每筆都是 0.1 的欄(平均有捨入誤差)轉成 0" $ do
      let m = Matrix 3 1 (U.replicate 3 0.1)
      (applyScaler (fitScaler m) m).cells `shouldBeNearV` [0, 0, 0]
    it "applyScaler:欄數不合要丟例外" $
      evaluate (applyScaler scaler a23) `shouldThrow` complainsAbout "applyScaler"
    it "單一特徵時,梯度下降走到公式解" $ do
      let areas = Matrix raw.rows 1 (row (transpose raw) 0)
          s = fitScaler areas
          xs = addBias (applyScaler s areas)
          w = descend 500 0.1 (mseGrad xs prices) (U.replicate 2 0)
          slope = (w U.! 1) / (s.stds U.! 0)
      fmap fst (fitLine areas.cells prices) `shouldSatisfy` maybe False (closeTo 1e-6 slope)
    it "整批梯度下降學回房價公式" $
      descend 200 0.1 (mseGrad x prices) start `shouldSatisfy` nearTruth
    it "sgdEpoch:批次依序各走一步" $ do
      let one = Matrix 1 1 (U.fromList [1])
          batches = [(one, U.fromList [10]), (one, U.fromList [20])]
      -- 0 → 0 + 0.5*2*10 = 10 → 10 + 0.5*2*(20-10) = 20
      sgdEpoch 0.5 batches (U.fromList [0]) `shouldBeNearV` [20]
    it "miniBatches:洗過牌的批次,平均坪數不會一路變大" $ do
      let meanArea (m, _) = U.sum (row (transpose m) 0) / fromIntegral m.rows
          sorted vs = and (zipWith (<=) vs (drop 1 vs))
      [seed | seed <- [1 .. 30], sorted (map meanArea (miniBatches seed 16 raw prices))] `shouldBe` []
    it "SGD:30 輪小批次也學回房價公式" $ do
      let epoch w seed = sgdEpoch 0.02 (miniBatches seed 16 x prices) w
      foldl' epoch start [1 .. 30] `shouldSatisfy` nearTruth

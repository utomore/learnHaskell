-- | 可重現的亂數:同一個種子永遠得到同一串結果。送你,直接用。
module ML.Random
  ( uniforms
  , gaussians
  , shuffle
  ) where

import Data.Bits (xor)
import Data.List (sortOn, unfoldr)
import Data.Word (Word64)
import System.Random.SplitMix (mkSMGen, nextDouble)

-- | [0, 1) 均勻分布的無限數列。
uniforms :: Word64 -> [Double]
uniforms = unfoldr (Just . nextDouble) . mkSMGen

-- | 平均 0、標準差 1 的常態分布無限數列(Box–Muller 轉換)。
gaussians :: Word64 -> [Double]
gaussians = go . uniforms
  where
    -- 1 - u 落在 (0, 1],避免 log 0
    go (u : v : rest) = sqrt (-2 * log (1 - u)) * cos (2 * pi * v) : go rest
    go _ = []

-- | 洗牌:每個元素配一個亂數,照亂數排序。
--
-- 種子先和一個常數混合,才不會和 uniforms 用同一種子產生的資料共用亂數。
-- 共用的話,「照亂數排序」就等於「照資料大小排序」,完全沒洗到。
shuffle :: Word64 -> [a] -> [a]
shuffle seed = map snd . sortOn fst . zip (uniforms (seed `xor` 0x5DEECE66D1234567))

-- | ML 支線共用的型別。這裡的東西都是送你的,直接拿去用。
module ML.Types
  ( Vec
  , Matrix (..)
  , sameLen
  ) where

import Data.Vector.Unboxed qualified as U
import GHC.Stack (HasCallStack)

-- | 向量。Unboxed 代表裡面是一整塊連續的 Double,沒有指標也沒有 thunk:
-- 只要求值到 WHNF,每一格就都算完了。
type Vec = U.Vector Double

-- | 矩陣。row-major:第 i 列第 j 欄放在 cells 的第 (i * cols + j) 格。
data Matrix = Matrix
  { rows  :: !Int
  , cols  :: !Int
  , cells :: !Vec
  }
  deriving stock (Eq, Show)

-- | 長度相同才繼續,不同就丟例外並指出是哪個函式。
--
-- 為什麼不回傳 Maybe:長度不合是程式寫錯,不是使用者輸入錯,
-- 呼叫端沒有合理的補救方式。越早、越大聲地停下來越好。
sameLen :: HasCallStack => String -> Int -> Int -> a -> a
sameLen name a b result
  | a == b = result
  | otherwise =
      error (name <> ":長度不合,左邊 " <> show a <> "、右邊 " <> show b)

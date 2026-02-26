module Miso.OpenTelemetry.TraceFlags where

import Data.Bits ((.|.))
import Data.Word (Word8)
import GHC.Generics (Generic)
import Miso.JSON (Value (Number))
import Miso.Prelude

data TraceFlags = TraceFlags
    { sampled :: Bool
    -- ^ Denotes that the caller may have recorded trace data. When unset, the caller did not record trace data out-of-band.
    , random :: Bool
    -- ^ Denotes that at least the right-most 7 bytes of the trace-id have been selected randomly (or pseudo-randomly) with uniform distribution.
    }
    deriving stock (Generic, Show, Eq)

instance Monoid TraceFlags where
    mempty = TraceFlags{sampled = False, random = False}

instance Semigroup TraceFlags where
    a <> b =
        TraceFlags
            { sampled = a.sampled || b.sampled
            , random = a.random || b.random
            }

toInt :: TraceFlags -> Word8
toInt TraceFlags{..} = iSampled .|. iRandom
  where
    iSampled
        | sampled = 1
        | otherwise = 0
    iRandom
        | random = 2
        | otherwise = 0

toJSON :: TraceFlags -> Value
toJSON = Number . fromIntegral . toInt

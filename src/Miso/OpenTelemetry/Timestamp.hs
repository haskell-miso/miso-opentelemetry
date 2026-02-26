module Miso.OpenTelemetry.Timestamp (Timestamp, now, toJSON) where

import Data.Word (Word64)
import GHC.Generics
import Miso.FFI.QQ (js)
import Miso.JSON (Value (String))
import Miso.Prelude hiding (now)
import Miso.String (ToMisoString)

-- | Nanoseconds since Unix epoch.
newtype Timestamp = Timestamp {ns :: Word64}
    deriving stock (Generic)
    deriving newtype (Show, Eq)

now :: IO Timestamp
now =
    Timestamp
        . (1_000_000 *)
        . (round @Double)
        <$> [js| return Date.now(); |]

instance ToMisoString Timestamp where
    toMisoString = toMisoString . show @Word64 . ns

toJSON :: Timestamp -> Value
toJSON = String . toMisoString

module Miso.JSON.Proto where

import Data.Int (Int64)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Miso.JSON (Value (..), object, (.=))
import Miso.Prelude hiding (Object)

toProto :: Value -> Value
toProto (Number d)
    | floor @_ @Int64 d == ceiling d =
        object ["intValue" .= String (toMisoString . show @Int64 . floor $ d)]
    | otherwise = object ["doubleValue" .= d]
toProto (Bool b) = object ["boolValue" .= b]
toProto (String s) = object ["stringValue" .= s]
toProto (Array values) = object ["arrayValue" .= object ["values" .= Array (toProto <$> values)]]
toProto (Object map) = object ["kvlistValue" .= object ["values" .= mapToProto map]]
toProto Null = object []

mapToProto :: Map MisoString Value -> Value
mapToProto =
    Array
        . fmap (\(k, v) -> object ["key" .= k, "value" .= toProto v])
        . Map.toList

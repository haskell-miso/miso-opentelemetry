module Miso.OpenTelemetry.Resource where

import Data.Map.Strict (Map)
import Miso.JSON (Value, object, (.=))
import Miso.JSON.Proto (mapToProto)
import Miso.Prelude

newtype Resource = Resource
    { attributes :: Map MisoString Value
    }

toJSON :: Resource -> Value
toJSON Resource{..} = object ["attributes" .= mapToProto attributes]

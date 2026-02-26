module Miso.OpenTelemetry.Scope where

import Data.Map.Strict (Map)
import Miso.JSON (Value, object, (.=))
import Miso.JSON.Proto (mapToProto)
import Miso.Prelude

data Scope = Scope
    { name :: MisoString
    , version :: MisoString
    , attributes :: Map MisoString Value
    }

toJSON :: Scope -> Value
toJSON Scope{..} =
    object
        ["name" .= name, "version" .= version, "attributes" .= mapToProto attributes]

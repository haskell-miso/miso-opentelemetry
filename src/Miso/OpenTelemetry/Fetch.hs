module Miso.OpenTelemetry.Fetch where

import Data.Map.Strict qualified as Map
import Miso.Fetch qualified as Miso
import Miso.JSON (FromJSON, ToJSON)
import Miso.Prelude
import Miso.OpenTelemetry.TraceParent qualified as TraceParent

postJSON'
    :: forall error body return parent model action
     . (FromJSVal error, ToJSON body, FromJSON return)
    => MisoString
    -> body
    -> [(MisoString, MisoString)]
    -> (Response return -> action)
    -> (Response error -> action)
    -> Effect parent model action
postJSON' url body_ headers_ =
    Miso.postJSON' url body_
        $ Map.toList
        . Map.fromList
        $ TraceParent.withHeader headers_

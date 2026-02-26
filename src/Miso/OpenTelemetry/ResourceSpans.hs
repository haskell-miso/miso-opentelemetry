module Miso.OpenTelemetry.ResourceSpans where

import Miso.JSON (Value, object, (.=))
import Miso.OpenTelemetry.Resource (Resource)
import Miso.OpenTelemetry.Resource qualified as Resource
import Miso.OpenTelemetry.ScopeSpans (ScopeSpans)
import Miso.OpenTelemetry.ScopeSpans qualified as ScopeSpans
import Miso.Prelude

data ResourceSpans = ResourceSpans
    { resource :: Resource
    , scopeSpans :: [ScopeSpans]
    }

toJSON :: ResourceSpans -> IO Value
toJSON ResourceSpans{..} = do
    scopeSpans <- mapM ScopeSpans.toJSON scopeSpans
    pure
        $ object ["resource" .= Resource.toJSON resource, "scopeSpans" .= scopeSpans]

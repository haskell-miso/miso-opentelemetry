module Miso.OpenTelemetry.ResourceLogs where

import Miso.JSON (Value, object, (.=))
import Miso.OpenTelemetry.Resource (Resource)
import Miso.OpenTelemetry.Resource qualified as Resource
import Miso.OpenTelemetry.ScopeLogs (ScopeLogs)
import Miso.OpenTelemetry.ScopeLogs qualified as ScopeLogs
import Miso.Prelude

data ResourceLogs = ResourceLogs
    { resource :: Resource
    , scopeLogs :: [ScopeLogs]
    }

toJSON :: ResourceLogs -> IO Value
toJSON ResourceLogs{..} = do
    scopeLogs <- mapM ScopeLogs.toJSON scopeLogs
    pure
        $ object ["resource" .= Resource.toJSON resource, "scopeLogs" .= scopeLogs]

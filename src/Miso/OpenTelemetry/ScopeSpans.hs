module Miso.OpenTelemetry.ScopeSpans where

import Miso.JSON (Value, object, (.=))
import Miso.OpenTelemetry.Scope (Scope)
import Miso.OpenTelemetry.Scope qualified as Scope
import Miso.OpenTelemetry.Span (Span)
import Miso.OpenTelemetry.Span qualified as Span
import Miso.Prelude

data ScopeSpans = ScopeSpans
    { scope :: Scope
    , spans :: [Span]
    }

toJSON :: ScopeSpans -> IO Value
toJSON ScopeSpans{..} = do
    spans <- mapM Span.toJSON spans
    pure $ object ["scope" .= Scope.toJSON scope, "spans" .= spans]

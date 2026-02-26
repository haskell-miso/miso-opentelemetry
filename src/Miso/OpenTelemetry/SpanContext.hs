module Miso.OpenTelemetry.SpanContext where

import GHC.Generics (Generic)
import Miso.OpenTelemetry.SpanId (SpanId)
import Miso.OpenTelemetry.SpanId qualified as SpanId
import Miso.OpenTelemetry.TraceFlags (TraceFlags (..))
import Miso.OpenTelemetry.TraceId (TraceId)
import Miso.OpenTelemetry.TraceId qualified as TraceId
import Miso.Prelude

data SpanContext = SpanContext
    { traceId :: TraceId
    , spanId :: SpanId
    , traceFlags :: TraceFlags
    }
    deriving stock (Generic)

new :: IO SpanContext
new = do
    traceId <- TraceId.new
    spanId <- SpanId.new
    pure SpanContext{traceFlags = mempty, ..}

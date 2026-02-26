module Miso.OpenTelemetry.LogRecord where

import Data.Map.Strict (Map)
import Miso.JSON (Value (Null, Number), object, (.=))
import Miso.JSON.Proto (mapToProto, toProto)
import Miso.OpenTelemetry.Severity (Severity)
import Miso.OpenTelemetry.SpanContext (SpanContext (..))
import Miso.OpenTelemetry.SpanId qualified as SpanId
import Miso.OpenTelemetry.Timestamp (Timestamp)
import Miso.OpenTelemetry.Timestamp qualified as Timestamp
import Miso.OpenTelemetry.TraceId qualified as TraceId
import Miso.Prelude

data LogRecord = LogRecord
    { timestamp :: Timestamp
    , context :: Maybe SpanContext
    , severity :: Severity
    , body :: Value
    , attributes :: Map MisoString Value
    , eventName :: Maybe MisoString
    }

toJSON :: LogRecord -> IO Value
toJSON LogRecord{..} = do
    let severityNumber = Number . fromIntegral . fromEnum $ severity
    traceId <- maybe (pure Null) (TraceId.toJSON . traceId) context
    spanId <- maybe (pure Null) (SpanId.toJSON . spanId) context
    pure
        . object
        . filter (\(_, v) -> v /= Null)
        $ [ "observedTimeUnixNano" .= Timestamp.toJSON timestamp
          , "severityNumber" .= severityNumber
          , "body" .= toProto body
          , "attributes" .= mapToProto attributes
          , "traceId" .= traceId
          , "spanId" .= spanId
          , "eventName" .= eventName
          ]

{-# LANGUAGE DuplicateRecordFields #-}

module Miso.OpenTelemetry.Span where

import Data.Map.Strict (Map)
import Data.Maybe (isJust)
import GHC.Generics (Generic)
import Miso.JSON (Value (Null), object, (.=))
import Miso.JSON.Proto (mapToProto)
import Miso.OpenTelemetry.SpanContext (SpanContext (..))
import Miso.OpenTelemetry.SpanId qualified as SpanId
import Miso.OpenTelemetry.SpanKind (SpanKind)
import Miso.OpenTelemetry.SpanKind qualified as SpanKind
import Miso.OpenTelemetry.Timestamp (Timestamp)
import Miso.OpenTelemetry.Timestamp qualified as Timestamp
import Miso.OpenTelemetry.TraceFlags qualified as TraceFlags
import Miso.OpenTelemetry.TraceId qualified as TraceId
import Miso.Prelude

data Span = Span
    { name :: MisoString
    , parent :: Maybe Span
    , context :: SpanContext
    , kind :: SpanKind
    , startTime :: Timestamp
    , endTime :: Maybe Timestamp
    , attributes :: Map MisoString Value
    }
    deriving stock (Generic)

toJSON :: Span -> IO Value
toJSON Span{..} = do
    traceId <- TraceId.toJSON context.traceId
    spanId <- SpanId.toJSON context.spanId
    parentSpanId <- maybe (pure Null) (SpanId.toJSON . (.context.spanId)) parent
    pure
        . object
        . filter (\(_, v) -> v /= Null)
        $ [ "traceId" .= traceId
          , "spanId" .= spanId
          , "parentSpanId" .= parentSpanId
          , "flags" .= TraceFlags.toJSON context.traceFlags
          , "name" .= name
          , "kind" .= SpanKind.toJSON kind
          , "startTimeUnixNano" .= Timestamp.toJSON startTime
          , "endTimeUnixNano" .= (Timestamp.toJSON <$> endTime)
          , "attributes" .= mapToProto attributes
          ]

instance ToArgs Span where
    toArgs :: Span -> IO [JSVal]
    toArgs = fmap pure . toJSVal . toJSON

end :: Span -> IO Span
end span
    | isJust span.endTime = pure span
    | otherwise = do
        endTime <- Just <$> Timestamp.now
        pure span{endTime}

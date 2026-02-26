module Miso.OpenTelemetry.TraceParent where

import Data.IORef (readIORef)
import Data.Map.Strict qualified as Map
import Data.Word (Word8)
import Miso.Fetch qualified as Miso
import Miso.JSON (FromJSON, ToJSON)
import Miso.OpenTelemetry.Span (Span (..))
import Miso.OpenTelemetry.SpanContext (SpanContext (..))
import Miso.OpenTelemetry.SpanId (SpanId)
import Miso.OpenTelemetry.SpanId qualified as SpanId
import Miso.OpenTelemetry.TraceFlags (TraceFlags)
import Miso.OpenTelemetry.TraceId (TraceId)
import Miso.OpenTelemetry.TraceId qualified as TraceId
import Miso.OpenTelemetry.Tracer (globalActiveSpan)
import Miso.Prelude
import Miso.String qualified as MisoString
import Text.Printf (printf)
import Miso.OpenTelemetry.TraceFlags qualified as TraceFlags
import Data.Maybe (maybeToList)
import System.IO.Unsafe (unsafePerformIO)

data TraceParent = TraceParent
    { version :: Word8
    , traceId :: TraceId
    , spanId :: SpanId
    , traceFlags :: TraceFlags
    }

toHex :: TraceParent -> IO MisoString
toHex TraceParent{..} = do
    traceId <- TraceId.toHex traceId
    spanId <- SpanId.toHex spanId
    pure
        . MisoString.intercalate "-"
        $ [ toMisoString @String . printf "%02x" $ version
          , traceId
          , spanId
          , toMisoString @String . printf "%02x" . TraceFlags.toInt $ traceFlags
          ]

header :: IO [(MisoString, MisoString)]
header = do
    readIORef globalActiveSpan >>= fmap maybeToList . mapM \Span{context = SpanContext{..}} ->
        ("traceparent",) <$> toHex TraceParent{version = 0, ..}

withHeader :: [(MisoString, MisoString)] -> [(MisoString, MisoString)]
withHeader = let !traceparent = unsafePerformIO header in (traceparent <>)

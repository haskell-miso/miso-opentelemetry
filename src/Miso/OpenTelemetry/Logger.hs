module Miso.OpenTelemetry.Logger where

import Data.IORef (readIORef)
import Miso.FFI.QQ (js)
import Miso.JSON qualified as JSON
import Miso.OpenTelemetry.LogRecord (LogRecord (..))
import Miso.OpenTelemetry.LogRecordExporter qualified as LogRecordExporter
import Miso.OpenTelemetry.Severity (Severity (..))
import Miso.OpenTelemetry.Span qualified as Span
import Miso.OpenTelemetry.Timestamp qualified as Timestamp
import Miso.OpenTelemetry.Tracer (globalActiveSpan)
import Miso.Prelude
import System.IO.Unsafe (unsafePerformIO)

console :: Severity -> JSON.Value -> IO ()
console severity val
    | severity >= Info && severity < Warn = [js| console.log(${val}); |]
    | severity >= Warn && severity < Error = [js| console.warn(${val}); |]
    | severity >= Error = [js| console.error(${val}); |]
    | otherwise = pure ()

log
    :: forall parent model action
     . Severity
    -> JSON.Value
    -> Effect parent model action
log severity body = io_ $ LogRecordExporter.export logRecord
  where
    logRecord = LogRecord{attributes = mempty, eventName = Nothing, ..}
    !(timestamp, context) = unsafePerformIO do
        timestamp <- Timestamp.now
        context <- fmap Span.context <$> readIORef globalActiveSpan
        console severity body
        pure (timestamp, context)

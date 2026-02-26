module Miso.OpenTelemetry.Tracer where

import Data.Function ((&))
import Data.IORef (IORef, newIORef, readIORef, writeIORef)
import Miso.OpenTelemetry.Span (Span (..))
import Miso.OpenTelemetry.Span qualified as Span
import Miso.OpenTelemetry.SpanContext (SpanContext (..))
import Miso.OpenTelemetry.SpanContext qualified as SpanContext
import Miso.OpenTelemetry.SpanExporter qualified as SpanExporter
import Miso.OpenTelemetry.SpanId qualified as SpanId
import Miso.OpenTelemetry.SpanKind (SpanKind)
import Miso.OpenTelemetry.Timestamp qualified as Timestamp
import Miso.Prelude
import System.IO.Unsafe (unsafePerformIO)

data NewSpanParams = NewSpanParams
    { name :: MisoString
    , kind :: SpanKind
    }

globalActiveSpan :: IORef (Maybe Span)
globalActiveSpan = unsafePerformIO . newIORef $ Nothing
{-# NOINLINE globalActiveSpan #-}

newSpan :: NewSpanParams -> IO Span
newSpan NewSpanParams{..} = do
    parent <- readIORef globalActiveSpan
    startTime <- Timestamp.now
    context <-
        parent & maybe SpanContext.new \Span{context} -> do
            spanId <- SpanId.new
            pure context{spanId}
    pure
        Span
            { endTime = Nothing
            , attributes = mempty
            , ..
            }

inSpan'
    :: forall parent model action
     . Span
    -> Effect parent model action
    -> Effect parent model action
inSpan' span action = do
    let !oldActiveSpan = unsafePerformIO do
            oldActiveSpan <- readIORef globalActiveSpan
            writeIORef globalActiveSpan $ Just span
            pure oldActiveSpan
    action
    io_ $ writeIORef globalActiveSpan oldActiveSpan

inSpan
    :: forall parent model action
     . Span
    -> Effect parent model action
    -> Effect parent model action
inSpan span action = do
    let !oldActiveSpan = unsafePerformIO do
            oldActiveSpan <- readIORef globalActiveSpan
            writeIORef globalActiveSpan $ Just span
            pure oldActiveSpan
    action
    io_ do
        -- action may have changed span attributes
        span <-
            maybe (fail "inSpan: missing global active span") pure
                =<< readIORef globalActiveSpan
        writeIORef globalActiveSpan oldActiveSpan
        SpanExporter.export =<< Span.end span

inNewSpan
    :: forall parent model action
     . NewSpanParams
    -> Effect parent model action
    -> Effect parent model action
inNewSpan params action = do
    let !span = unsafePerformIO $ newSpan params
    inSpan span action

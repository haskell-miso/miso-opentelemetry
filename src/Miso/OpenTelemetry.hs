{-# LANGUAGE DuplicateRecordFields #-}
{-# OPTIONS_GHC -Wno-partial-fields #-}

module Miso.OpenTelemetry
    ( module Miso.OpenTelemetry
    , Resource (..)
    , Scope (..)
    , Severity
    , Timestamp
    , SpanContext
    , Span
    , inNewSpan
    , log
    )
where

import Data.IORef (IORef, modifyIORef', newIORef, readIORef)
import Data.IntMap.Strict (IntMap)
import Data.IntMap.Strict qualified as IntMap
import Miso.OpenTelemetry.Logger (log)
import Miso.OpenTelemetry.Resource (Resource (..))
import Miso.OpenTelemetry.Scope (Scope (..))
import Miso.OpenTelemetry.Severity (Severity)
import Miso.OpenTelemetry.Span (Span)
import Miso.OpenTelemetry.SpanContext (SpanContext)
import Miso.OpenTelemetry.Timestamp (Timestamp)
import Miso.OpenTelemetry.Tracer (NewSpanParams (..), inNewSpan)
import Miso.OpenTelemetry.Tracer qualified as Tracer
import Miso.Prelude hiding (log)
import System.IO.Unsafe (unsafePerformIO)

data TraceEdge
    = BeginTrace
        { key :: Int
        , params :: NewSpanParams
        }
    | EndTrace {key :: Int}

class Traced action where
    edge :: action -> Maybe TraceEdge
    spanParams :: action -> Maybe NewSpanParams

instrument
    :: forall parent model action
     . (Traced action)
    => Component parent model action
    -> Component parent model action
instrument c = c{update}
  where
    rootSpans :: IORef (IntMap Span)
    rootSpans = unsafePerformIO $ newIORef mempty
    lookupSpan :: Int -> IO (Maybe Span)
    lookupSpan key = IntMap.lookup key <$> readIORef rootSpans
    newTrace :: Int -> NewSpanParams -> IO Span
    newTrace key params = do
        span <- Tracer.newSpan params
        modifyIORef' rootSpans $ IntMap.insert key span
        pure span
    beginTrace :: Int -> NewSpanParams -> IO Span
    beginTrace key params = do
        maybe (newTrace key params) pure =<< lookupSpan key
    update :: action -> Effect parent model action
    update action = do
        let !wrap = unsafePerformIO
                $ case edge action of
                    Nothing -> pure id
                    Just BeginTrace{..} -> do
                        currentSpan <- beginTrace key params
                        pure $ Tracer.inSpan' currentSpan
                    Just EndTrace{..} -> do
                        maybeSpan <- lookupSpan key
                        modifyIORef' rootSpans $ IntMap.delete key
                        pure $ maybe id Tracer.inSpan maybeSpan
        wrap . maybe id Tracer.inNewSpan (spanParams action) $ c.update action

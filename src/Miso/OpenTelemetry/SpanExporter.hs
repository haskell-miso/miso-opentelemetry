module Miso.OpenTelemetry.SpanExporter where

import Data.IORef (IORef, newIORef, readIORef)
import Miso.FFI qualified as FFI
import Miso.JSON ((.=))
import Miso.JSON qualified as JSON
import Miso.OpenTelemetry.Resource (Resource (..))
import Miso.OpenTelemetry.ResourceSpans (ResourceSpans (..))
import Miso.OpenTelemetry.ResourceSpans qualified as ResourceSpans
import Miso.OpenTelemetry.Scope (Scope (..))
import Miso.OpenTelemetry.ScopeSpans (ScopeSpans (..))
import Miso.OpenTelemetry.Span (Span)
import Miso.Prelude
import System.IO.Unsafe (unsafePerformIO)

globalScope :: IORef Scope
globalScope =
    unsafePerformIO
        . newIORef
        $ Scope
            { name = mempty
            , version = mempty
            , attributes = mempty
            }
{-# NOINLINE globalScope #-}

url :: IORef MisoString
url = unsafePerformIO . newIORef $ mempty
{-# NOINLINE url #-}

export :: Span -> IO ()
export span = do
    url <- readIORef url
    scope <- readIORef globalScope
    resourceSpans <-
        ResourceSpans.toJSON
            ResourceSpans
                { resource = Resource{attributes = mempty}
                , scopeSpans = [ScopeSpans{scope, spans = [span]}]
                }
    body <-
        toJSVal . JSON.encode . JSON.object $ ["resourceSpans" .= [resourceSpans]]
    FFI.fetch @()
        url
        "POST"
        (Just body)
        [contentType =: applicationJSON, accept =: applicationJSON]
        (const $ pure ())
        (consoleError . FFI.body)
        JSON

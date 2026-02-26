module Miso.OpenTelemetry.LogRecordExporter where

import Data.IORef (IORef, newIORef, readIORef)
import Miso.FFI qualified as FFI
import Miso.JSON ((.=))
import Miso.JSON qualified as JSON
import Miso.OpenTelemetry.LogRecord (LogRecord)
import Miso.OpenTelemetry.Resource (Resource (..))
import Miso.OpenTelemetry.ResourceLogs (ResourceLogs (..))
import Miso.OpenTelemetry.ResourceLogs qualified as ResourceLogs
import Miso.OpenTelemetry.ScopeLogs (ScopeLogs (..))
import Miso.OpenTelemetry.SpanExporter (globalScope)
import Miso.Prelude
import System.IO.Unsafe (unsafePerformIO)

url :: IORef MisoString
url = unsafePerformIO . newIORef $ mempty
{-# NOINLINE url #-}

export :: LogRecord -> IO ()
export logRecord = do
    url <- readIORef url
    scope <- readIORef globalScope
    resourceLogs <-
        ResourceLogs.toJSON
            ResourceLogs
                { resource = Resource{attributes = mempty}
                , scopeLogs = [ScopeLogs{scope, logRecords = [logRecord]}]
                }
    body <-
        toJSVal . JSON.encode . JSON.object $ ["resourceLogs" .= [resourceLogs]]
    FFI.fetch @()
        url
        "POST"
        (Just body)
        [contentType =: applicationJSON, accept =: applicationJSON]
        (const $ pure ())
        (consoleError . FFI.body)
        JSON

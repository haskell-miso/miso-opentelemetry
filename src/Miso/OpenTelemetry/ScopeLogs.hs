module Miso.OpenTelemetry.ScopeLogs where

import Miso.JSON (Value, object, (.=))
import Miso.OpenTelemetry.LogRecord (LogRecord)
import Miso.OpenTelemetry.LogRecord qualified as LogRecord
import Miso.OpenTelemetry.Scope (Scope)
import Miso.OpenTelemetry.Scope qualified as Scope
import Miso.Prelude

data ScopeLogs = ScopeLogs
    { scope :: Scope
    , logRecords :: [LogRecord]
    }

toJSON :: ScopeLogs -> IO Value
toJSON ScopeLogs{..} = do
    logRecords <- mapM LogRecord.toJSON logRecords
    pure $ object ["scope" .= Scope.toJSON scope, "logRecords" .= logRecords]

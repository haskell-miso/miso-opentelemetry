module Miso.OpenTelemetry.SpanKind (SpanKind (..), toJSON) where

import Miso.JSON (Value (Number))
import Miso.Prelude
import Miso.String (ToMisoString)
import Miso.String qualified as MisoString

data SpanKind
    = Unspecified
    | -- | Default value. Indicates that the span represents an internal operation within an application,
      -- as opposed to an operations with remote parents or children.
      Internal
    | -- | Indicates that the span covers server-side handling of a synchronous RPC or other remote request.
      -- This span is the child of a remote @Client@ span that was expected to wait for a response.
      Server
    | -- | Indicates that the span describes a synchronous request to some remote service.
      -- This span is the parent of a remote @Server@ span and waits for its response.
      Client
    | -- | Indicates that the span describes the parent of an asynchronous request.
      -- This parent span is expected to end before the corresponding child @Producer@ span,
      -- possibly even before the child span starts. In messaging scenarios with batching,
      -- tracing individual messages requires a new @Producer@ span per message to be created.
      Producer
    | -- | Indicates that the span describes the child of an asynchronous @Producer@ request.
      Consumer
    deriving stock (Show, Eq, Enum, Bounded)

instance ToMisoString SpanKind where
    toMisoString = MisoString.toUpper . toMisoString . show

toJSON :: SpanKind -> Value
toJSON = Number . fromIntegral . fromEnum

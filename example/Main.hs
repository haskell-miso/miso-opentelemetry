module Main where

import Control.Concurrent (threadDelay)
import Control.Lens ((+=))
import Data.Generics.Labels ()
import Data.IORef (writeIORef)
import GHC.Generics (Generic)
import Miso.Html.Element (button_)
import Miso.Html.Event (onClick)
import Miso.OpenTelemetry
import Miso.OpenTelemetry.LogRecordExporter qualified as LogRecordExporter
import Miso.OpenTelemetry.Logger qualified as Logger
import Miso.OpenTelemetry.Severity (Severity (Info))
import Miso.OpenTelemetry.SpanExporter qualified as SpanExporter
import Miso.OpenTelemetry.SpanKind (SpanKind (Client))
import Miso.OpenTelemetry.Tracer (NewSpanParams (..))
import Miso.Prelude hiding (update, view)

newtype Model = Model {count :: Int}
    deriving stock (Generic, Show, Eq)

initialModel :: Model
initialModel = Model{count = 0}

data Action
    = NoOp
    | Start Int
    | End Int
    deriving stock (Eq, Show)

instance Traced Action where
    edge NoOp = Nothing
    edge (Start key) =
        Just BeginTrace{key, params = NewSpanParams{name = "rootSpan", kind = Client}}
    edge (End key) = Just EndTrace{key}
    spanParams NoOp = Nothing
    spanParams action = Just NewSpanParams{name = toMisoString $ show action, kind = Client}

update :: forall parent. Action -> Effect parent Model Action
update NoOp = pure ()
update (Start key) = do
    #count += 1
    withSink \sink -> do
        threadDelay 1_000_000
        sink $ End key
update (End _) = Logger.log Info "The end"

view :: Model -> View Model Action
view Model{..} = button_ [onClick (Start count)] [text "Click me"]

main :: IO ()
main = do
    writeIORef SpanExporter.url "http://localhost:4318/v1/traces"
    writeIORef
        SpanExporter.globalScope
        Scope{name = "example", version = "0.0.1", attributes = mempty}
    writeIORef LogRecordExporter.url "http://localhost:4318/v1/logs"
    reload
        . startApp defaultEvents
        . instrument
        $ component
            initialModel
            update
            view

module Miso.OpenTelemetry.Severity (Severity (..), toJSON) where

import GHC.Generics (Generic)
import Miso.JSON (Value (String))
import Miso.Prelude
import Miso.String (ToMisoString (..))
import Miso.String qualified as MisoString

data Severity
    = Trace
    | Trace2
    | Trace3
    | Trace4
    | Debug
    | Debug2
    | Debug3
    | Debug4
    | Info
    | Info2
    | Info3
    | Info4
    | Warn
    | Warn2
    | Warn3
    | Warn4
    | Error
    | Error2
    | Error3
    | Error4
    | Fatal
    | Fatal2
    | Fatal3
    | Fatal4
    deriving stock (Generic, Show, Eq, Ord, Bounded)

instance ToMisoString Severity where
    toMisoString = MisoString.toUpper . toMisoString . show

instance Enum Severity where
    toEnum 1 = Trace
    toEnum 2 = Trace2
    toEnum 3 = Trace3
    toEnum 4 = Trace4
    toEnum 5 = Debug
    toEnum 6 = Debug2
    toEnum 7 = Debug3
    toEnum 8 = Debug4
    toEnum 9 = Info
    toEnum 10 = Info2
    toEnum 11 = Info3
    toEnum 12 = Info4
    toEnum 13 = Warn
    toEnum 14 = Warn2
    toEnum 15 = Warn3
    toEnum 16 = Warn4
    toEnum 17 = Error
    toEnum 18 = Error2
    toEnum 19 = Error3
    toEnum 20 = Error4
    toEnum 21 = Fatal
    toEnum 22 = Fatal2
    toEnum 23 = Fatal3
    toEnum 24 = Fatal4
    toEnum _ = error "Enum.Severity.toEnum: bad argument"
    fromEnum Trace = 1
    fromEnum Trace2 = 2
    fromEnum Trace3 = 3
    fromEnum Trace4 = 4
    fromEnum Debug = 5
    fromEnum Debug2 = 6
    fromEnum Debug3 = 7
    fromEnum Debug4 = 8
    fromEnum Info = 9
    fromEnum Info2 = 10
    fromEnum Info3 = 11
    fromEnum Info4 = 12
    fromEnum Warn = 13
    fromEnum Warn2 = 14
    fromEnum Warn3 = 15
    fromEnum Warn4 = 16
    fromEnum Error = 17
    fromEnum Error2 = 18
    fromEnum Error3 = 19
    fromEnum Error4 = 20
    fromEnum Fatal = 21
    fromEnum Fatal2 = 22
    fromEnum Fatal3 = 23
    fromEnum Fatal4 = 24

toJSON :: Severity -> Value
toJSON = String . toMisoString

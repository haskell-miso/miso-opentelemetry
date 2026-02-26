module Miso.OpenTelemetry.TraceId (TraceId, new, fromHex, toHex, toJSON) where

import GHC.Generics (Generic)
import Miso.FFI.QQ (js)
import Miso.JSON (Value (String))
import Miso.Prelude hiding (new)

-- | A valid trace identifier is a 16-byte array with at least one non-zero byte.
newtype TraceId = TraceId Uint8Array
    deriving stock (Generic)
    deriving newtype (FromJSVal, ToJSVal)

new :: IO TraceId
new = [js| return self.crypto.getRandomValues(new Uint8Array(16)); |]

fromHex :: MisoString -> IO (Either MisoString TraceId)
fromHex str =
    [js|
        try {
            const array = Uint8Array.fromHex(${str});
            if (array.length != 16)
                throw new Error("wrong length");
            }
            if (array.every(byte => byte == 0)) {
                throw new Error("all zero");
            }
            return array;
        } catch (error) {
            return error.fromString();
        };
    |]
        >>= \result -> do
            fromJSVal result >>= \case
                Just traceId -> pure . Right $ traceId
                Nothing ->
                    fromJSVal result >>= \case
                        Just errorStr -> pure . Left $ errorStr
                        Nothing -> pure . Left $ "unexpected return type"

toHex :: TraceId -> IO MisoString
toHex (TraceId traceId) = [js| return ${traceId}.toHex(); |]

toJSON :: TraceId -> IO Value
toJSON = fmap String . toHex

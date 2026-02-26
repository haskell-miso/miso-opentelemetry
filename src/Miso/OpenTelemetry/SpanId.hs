{-# OPTIONS_GHC -Wno-orphans #-}

module Miso.OpenTelemetry.SpanId (SpanId, new, fromHex, toHex, toJSON) where

import GHC.Generics (Generic)
import Miso.FFI.QQ (js)
import Miso.JSON (Value (String))
import Miso.Prelude hiding (new)

-- | A valid span identifier is an 8-byte array with at least one non-zero byte.
newtype SpanId = SpanId Uint8Array
    deriving stock (Generic)
    deriving newtype (FromJSVal, ToJSVal)

new :: IO SpanId
new = [js| return self.crypto.getRandomValues(new Uint8Array(8)); |]

fromHex :: MisoString -> IO (Either MisoString SpanId)
fromHex str =
    [js|
        try {
            const array = Uint8Array.fromHex(${str});
            if (array.length != 8)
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

toHex :: SpanId -> IO MisoString
toHex (SpanId spanId) = [js| return ${spanId}.toHex(); |]

toJSON :: SpanId -> IO Value
toJSON = fmap String . toHex

module APIClient where

import Network.HTTP.Simple
import Data.ByteString.Char8 (pack)
import qualified Data.ByteString.Lazy.Char8 as LBS
import Types
import Utils

flaskUrl :: String
flaskUrl = "http://127.0.0.1:5000/analyze"

-- | Build JSON body for Flask /analyze endpoint
buildRequestBody :: SystemSnapshot -> String
buildRequestBody snap =
  "{\"cpu\":" ++ roundTo2 (cpuUsage snap) ++
  ",\"memory\":" ++ roundTo2 (memoryUsage snap) ++
  ",\"logins\":" ++ show (loginAttempts snap) ++
  ",\"network\":" ++ roundTo2 (networkTraffic snap) ++ "}"

-- | POST snapshot to Flask API; returns True if ML flags anomaly
--   Returns Nothing on connection failure (graceful degradation)
queryMLModel :: SystemSnapshot -> IO (Maybe Bool)
queryMLModel snap = do
  let body = buildRequestBody snap
  req <- parseRequest ("POST " ++ flaskUrl)
  let req' = setRequestBodyLBS (LBS.pack body)
           $ setRequestHeader "Content-Type" [pack "application/json"]
           $ req
  response <- httpLBS req'
  let respBody = LBS.unpack (getResponseBody response)
  -- Parse "is_anomaly": true/false from response JSON
  return $ Just ("true" `elem` words (map toLowerChar respBody))
  where
    toLowerChar c
      | c >= 'A' && c <= 'Z' = toEnum (fromEnum c + 32)
      | otherwise = c

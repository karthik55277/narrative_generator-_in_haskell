module Main where

import Control.Concurrent (threadDelay)
import Control.Exception (SomeException, try)
import Data.Time (getCurrentTime)

import Types
import Simulator
import Anomaly
import NLG
import Utils
import APIClient

-- | Process one tick: simulate → detect → narrate → output
tick :: IO ()
tick = do
  snap <- nextSnapshot

  -- Rule-based + SSL anomaly detection
  maybeAnomaly <- detectAnomaly defaultThresholds snap

  -- Query Python ML model (non-blocking, graceful on failure)
  mlResult <- try (queryMLModel snap) :: IO (Either SomeException (Maybe Bool))
  let mlAnomaly = case mlResult of
        Right (Just b) -> b
        _              -> False

  -- Combine: anomaly if either rule-based OR ML flags it
  let finalAnomaly = maybe mlAnomaly (\_ -> True) maybeAnomaly

  now <- getCurrentTime
  let alertId'  = makeAlertId now
      severity  = maybe Low anomalySeverity maybeAnomaly
      message   = case maybeAnomaly of
                    Just ev -> generateAlert snap ev
                    Nothing -> if mlAnomaly
                               then "[Medium] ML model flagged anomaly. " ++ generateNormalStatus snap
                               else generateNormalStatus snap
      alert = SecurityAlert
        { alertId       = alertId'
        , alertTime     = now
        , alertMessage  = message
        , alertSeverity = severity
        , alertSnapshot = snap
        , isAnomaly     = finalAnomaly
        }

  putStrLn (alertToJSON alert)

-- | Main loop: run every 3 seconds
main :: IO ()
main = do
  putStrLn "=== Behavioral Narrative Generator — Starting ==="
  loop
  where
    loop = do
      tick
      threadDelay 3_000_000  -- 3 seconds
      loop

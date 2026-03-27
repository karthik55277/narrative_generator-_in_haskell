module Anomaly where

import Data.Time (getCurrentTime)
import Types
import SSLModel

-- | Thresholds for rule-based detection
data Thresholds = Thresholds
  { thCpu     :: Double
  , thMemory  :: Double
  , thLogins  :: Int
  , thNetwork :: Double
  , thScore   :: Double
  }

defaultThresholds :: Thresholds
defaultThresholds = Thresholds
  { thCpu     = 85.0
  , thMemory  = 90.0
  , thLogins  = 10
  , thNetwork = 400.0
  , thScore   = 0.45
  }

-- | Classify severity from anomaly score
scoreSeverity :: Double -> Severity
scoreSeverity s
  | s >= 0.80 = Critical
  | s >= 0.60 = High
  | s >= 0.40 = Medium
  | otherwise = Low

-- | Rule-based check: returns True if any threshold is breached
ruleTriggered :: Thresholds -> SystemSnapshot -> Bool
ruleTriggered th snap =
     cpuUsage snap      > thCpu th
  || memoryUsage snap   > thMemory th
  || loginAttempts snap > thLogins th
  || networkTraffic snap > thNetwork th

-- | Combine rule-based + SSL score to produce an AnomalyEvent
--   ML result (from Python API) is merged in Main.hs
detectAnomaly :: Thresholds -> SystemSnapshot -> IO (Maybe AnomalyEvent)
detectAnomaly th snap = do
  now <- getCurrentTime
  let fv    = extractFeatures defaultBounds snap
      score = anomalyScore fv
      rule  = ruleTriggered th snap
  if rule || score > thScore th
    then return $ Just AnomalyEvent
           { anomalyTime     = now
           , anomalyScore    = score
           , anomalySeverity = scoreSeverity score
           , anomalyFeatures = fv
           , anomalySource   = if rule then "rule-based" else "ssl-score"
           }
    else return Nothing

module Types where

import Data.Time (UTCTime)

-- | Raw system telemetry snapshot
data SystemSnapshot = SystemSnapshot
  { snapshotTime     :: UTCTime
  , cpuUsage         :: Double   -- 0.0 - 100.0
  , memoryUsage      :: Double   -- 0.0 - 100.0
  , loginAttempts    :: Int
  , networkTraffic   :: Double   -- MB/s
  } deriving (Show, Eq)

-- | SSL-style feature vector (normalized)
data FeatureVector = FeatureVector
  { fCpu      :: Double
  , fMemory   :: Double
  , fLogins   :: Double
  , fNetwork  :: Double
  } deriving (Show, Eq)

-- | Anomaly severity level
data Severity = Low | Medium | High | Critical
  deriving (Show, Eq, Ord)

-- | A detected anomaly with context
data AnomalyEvent = AnomalyEvent
  { anomalyTime     :: UTCTime
  , anomalyScore    :: Double
  , anomalySeverity :: Severity
  , anomalyFeatures :: FeatureVector
  , anomalySource   :: String    -- "rule-based" | "ml-model"
  } deriving (Show, Eq)

-- | Final alert sent to frontend / API
data SecurityAlert = SecurityAlert
  { alertId       :: String
  , alertTime     :: UTCTime
  , alertMessage  :: String
  , alertSeverity :: Severity
  , alertSnapshot :: SystemSnapshot
  , isAnomaly     :: Bool
  } deriving (Show, Eq)

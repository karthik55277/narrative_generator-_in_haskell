module SSLModel where

import Types

-- | Normalization bounds (min, max) per feature
data NormBounds = NormBounds
  { cpuBounds     :: (Double, Double)
  , memBounds     :: (Double, Double)
  , loginBounds   :: (Double, Double)
  , networkBounds :: (Double, Double)
  }

defaultBounds :: NormBounds
defaultBounds = NormBounds
  { cpuBounds     = (0, 100)
  , memBounds     = (0, 100)
  , loginBounds   = (0, 50)
  , networkBounds = (0, 500)
  }

-- | Min-max normalization: scale value to [0, 1]
normalize :: (Double, Double) -> Double -> Double
normalize (lo, hi) x = (x - lo) / (hi - lo + 1e-9)

-- | Extract SSL-style feature vector from a raw snapshot
--   Simulates self-supervised representation: each feature is
--   independently normalized, mimicking contrastive SSL encoding.
extractFeatures :: NormBounds -> SystemSnapshot -> FeatureVector
extractFeatures bounds snap = FeatureVector
  { fCpu     = normalize (cpuBounds bounds)     (cpuUsage snap)
  , fMemory  = normalize (memBounds bounds)      (memoryUsage snap)
  , fLogins  = normalize (loginBounds bounds)    (fromIntegral $ loginAttempts snap)
  , fNetwork = normalize (networkBounds bounds)  (networkTraffic snap)
  }

-- | Euclidean distance between two feature vectors
--   Used to measure deviation from a "normal" baseline vector.
featureDistance :: FeatureVector -> FeatureVector -> Double
featureDistance a b = sqrt $ sum $ map (** 2)
  [ fCpu a    - fCpu b
  , fMemory a - fMemory b
  , fLogins a - fLogins b
  , fNetwork a - fNetwork b
  ]

-- | Baseline "normal" feature vector (learned from historical data)
normalBaseline :: FeatureVector
normalBaseline = FeatureVector
  { fCpu     = 0.35   -- ~35% CPU
  , fMemory  = 0.50   -- ~50% memory
  , fLogins  = 0.04   -- ~2 login attempts
  , fNetwork = 0.10   -- ~50 MB/s
  }

-- | Compute anomaly score: distance from baseline, scaled to [0, 1]
anomalyScore :: FeatureVector -> Double
anomalyScore fv = min 1.0 $ featureDistance fv normalBaseline / maxDistance
  where maxDistance = sqrt 4.0  -- max possible distance in 4D unit space

module Simulator where

import Data.Time (getCurrentTime)
import System.Random (randomRIO)
import Types

-- | Generate a normal system snapshot with slight random variation
normalSnapshot :: IO SystemSnapshot
normalSnapshot = do
  now  <- getCurrentTime
  cpu  <- randomRIO (20.0, 60.0)
  mem  <- randomRIO (40.0, 70.0)
  lgn  <- randomRIO (0, 4)
  net  <- randomRIO (10.0, 150.0)
  return SystemSnapshot
    { snapshotTime   = now
    , cpuUsage       = cpu
    , memoryUsage    = mem
    , loginAttempts  = lgn
    , networkTraffic = net
    }

-- | Generate an anomalous snapshot (simulates attack / overload)
anomalousSnapshot :: IO SystemSnapshot
anomalousSnapshot = do
  now  <- getCurrentTime
  cpu  <- randomRIO (85.0, 99.0)
  mem  <- randomRIO (88.0, 99.0)
  lgn  <- randomRIO (12, 40)
  net  <- randomRIO (380.0, 499.0)
  return SystemSnapshot
    { snapshotTime   = now
    , cpuUsage       = cpu
    , memoryUsage    = mem
    , loginAttempts  = lgn
    , networkTraffic = net
    }

-- | Randomly produce a snapshot: ~25% chance of anomaly
nextSnapshot :: IO SystemSnapshot
nextSnapshot = do
  roll <- randomRIO (1 :: Int, 4)
  if roll == 1 then anomalousSnapshot else normalSnapshot

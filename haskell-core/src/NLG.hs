module NLG where

import Data.List (intercalate)
import Types

-- | Generate a human-readable alert message from a snapshot + anomaly event
generateAlert :: SystemSnapshot -> AnomalyEvent -> String
generateAlert snap event =
  let triggers = identifyTriggers snap
      severity = show (anomalySeverity event)
      score    = round (anomalyScore event * 100) :: Int
      source   = anomalySource event
  in unwords
       [ "[" ++ severity ++ "]"
       , "Anomaly detected via " ++ source ++ "."
       , "Score: " ++ show score ++ "%."
       , describeContext triggers
       , recommendAction (anomalySeverity event)
       ]

-- | Identify which metrics are abnormal
identifyTriggers :: SystemSnapshot -> [String]
identifyTriggers snap = concat
  [ [ "CPU at " ++ fmt (cpuUsage snap) ++ "%" | cpuUsage snap > 80 ]
  , [ "Memory at " ++ fmt (memoryUsage snap) ++ "%" | memoryUsage snap > 85 ]
  , [ show (loginAttempts snap) ++ " login attempts" | loginAttempts snap > 8 ]
  , [ "Network spike: " ++ fmt (networkTraffic snap) ++ " MB/s" | networkTraffic snap > 350 ]
  ]
  where fmt d = show (round d :: Int)

-- | Build context sentence from trigger list
describeContext :: [String] -> String
describeContext [] = "System metrics are within normal range."
describeContext ts = "Elevated: " ++ intercalate ", " ts ++ "."

-- | Recommend action based on severity
recommendAction :: Severity -> String
recommendAction Low      = "Monitor closely."
recommendAction Medium   = "Investigate within 30 minutes."
recommendAction High     = "Immediate investigation required."
recommendAction Critical = "CRITICAL: Isolate system and escalate now."

-- | Generate a normal (no anomaly) status message
generateNormalStatus :: SystemSnapshot -> String
generateNormalStatus snap =
  "System nominal. CPU: " ++ fmt (cpuUsage snap) ++
  "%, Memory: " ++ fmt (memoryUsage snap) ++
  "%, Logins: " ++ show (loginAttempts snap) ++ "."
  where fmt d = show (round d :: Int)

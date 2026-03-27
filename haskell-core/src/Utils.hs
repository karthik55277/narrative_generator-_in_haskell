module Utils where

import Data.Time (UTCTime, formatTime, defaultTimeLocale)
import Numeric (showFFloat)
import Types

-- | Format UTCTime as ISO-8601 string
formatTimestamp :: UTCTime -> String
formatTimestamp = formatTime defaultTimeLocale "%Y-%m-%dT%H:%M:%SZ"

-- | Round Double to 2 decimal places for display
roundTo2 :: Double -> String
roundTo2 x = showFFloat (Just 2) x ""

-- | Severity to string (lowercase for JSON)
severityToStr :: Severity -> String
severityToStr Low      = "low"
severityToStr Medium   = "medium"
severityToStr High     = "high"
severityToStr Critical = "critical"

-- | Serialize a SecurityAlert to JSON string (no external deps)
alertToJSON :: SecurityAlert -> String
alertToJSON a =
  let snap = alertSnapshot a
      ts   = formatTimestamp (alertTime a)
  in unlines
       [ "{"
       , "  \"id\": \""       ++ alertId a ++ "\","
       , "  \"time\": \""     ++ ts ++ "\","
       , "  \"message\": \""  ++ escapeStr (alertMessage a) ++ "\","
       , "  \"severity\": \"" ++ severityToStr (alertSeverity a) ++ "\","
       , "  \"is_anomaly\": " ++ (if isAnomaly a then "true" else "false") ++ ","
       , "  \"metrics\": {"
       , "    \"cpu\": "      ++ roundTo2 (cpuUsage snap) ++ ","
       , "    \"memory\": "   ++ roundTo2 (memoryUsage snap) ++ ","
       , "    \"logins\": "   ++ show (loginAttempts snap) ++ ","
       , "    \"network\": "  ++ roundTo2 (networkTraffic snap)
       , "  }"
       , "}"
       ]

-- | Escape double quotes inside strings
escapeStr :: String -> String
escapeStr = concatMap (\c -> if c == '"' then "\\\"" else [c])

-- | Build a simple unique ID from timestamp
makeAlertId :: UTCTime -> String
makeAlertId t = "ALT-" ++ formatTime defaultTimeLocale "%H%M%S" t
  where formatTime = Data.Time.formatTime

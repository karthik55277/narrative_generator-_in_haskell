"""
simulator.py — Real-time system metrics simulator
Reads ACTUAL CPU, memory, and network stats from your machine via psutil.
Falls back to synthetic data if psutil is not installed.
Sends a snapshot to Flask /analyze every 3 seconds.
"""
import time, requests
from datetime import datetime, timezone

API_URL = "http://127.0.0.1:5000/analyze"

try:
    import psutil
    REAL_DATA = True
except ImportError:
    import random
    REAL_DATA = False
    print("[WARN] psutil not found — using synthetic data. Run: pip install psutil")

# Track previous net counters for MB/s calculation
_prev_net   = None
_prev_time  = None

def get_login_attempts():
    """Count failed SSH/login entries in system logs (Linux/macOS only)."""
    try:
        import subprocess
        result = subprocess.run(
            ["grep", "-c", "Failed password", "/var/log/auth.log"],
            capture_output=True, text=True, timeout=1
        )
        return int(result.stdout.strip())
    except Exception:
        return 0  # Windows or no log access — return 0

def make_snapshot():
    global _prev_net, _prev_time

    if not REAL_DATA:
        # Synthetic fallback
        return {
            "cpu":     round(random.uniform(20, 65), 2),
            "memory":  round(random.uniform(40, 75), 2),
            "logins":  random.randint(0, 5),
            "network": round(random.uniform(10, 200), 2),
        }

    # Real CPU (non-blocking, 1s interval built into psutil)
    cpu = psutil.cpu_percent(interval=1)

    # Real memory
    mem = psutil.virtual_memory().percent

    # Real network throughput in MB/s
    now      = time.time()
    net_now  = psutil.net_io_counters()
    if _prev_net and _prev_time:
        elapsed  = now - _prev_time
        bytes_sent_recv = (
            (net_now.bytes_sent - _prev_net.bytes_sent) +
            (net_now.bytes_recv - _prev_net.bytes_recv)
        )
        network = round(bytes_sent_recv / elapsed / 1_000_000, 2)  # bytes → MB/s
    else:
        network = 0.0
    _prev_net  = net_now
    _prev_time = now

    # Login attempts (Linux/macOS only; 0 on Windows)
    logins = get_login_attempts()

    return {
        "cpu":     round(cpu, 2),
        "memory":  round(mem, 2),
        "logins":  logins,
        "network": network,
    }

def run():
    mode = "REAL system metrics (psutil)" if REAL_DATA else "SYNTHETIC random data"
    print(f"=== Python Simulator → Flask API ===")
    print(f"=== Data source: {mode} ===")
    while True:
        payload = make_snapshot()
        try:
            resp = requests.post(API_URL, json=payload, timeout=3)
            data = resp.json()
            ts   = datetime.now(timezone.utc).strftime("%H:%M:%S")
            flag = "🚨" if data["is_anomaly"] else "✅"
            print(f"[{ts}] {flag} [{data['severity'].upper():8}] {data['message'][:80]}")
        except requests.exceptions.ConnectionError:
            print("[ERROR] Flask API not reachable. Is api.py running?")
        time.sleep(2)  # 2s between snapshots (1s used by cpu_percent)

if __name__ == "__main__":
    run()

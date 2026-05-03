#!/bin/bash
set -e

rm -f tmp/pids/server.pid

# Start Redis with memory limit and restart loop
start_redis() {
  while true; do
    echo "[entrypoint] Starting Redis..."
    /usr/bin/redis-server --maxmemory 128mb --maxmemory-policy allkeys-lru --save "" --appendonly no
    echo "[entrypoint] Redis exited ($?). Restarting in 3s..."
    sleep 3
  done
}

# Start Sidekiq with restart loop
start_sidekiq() {
  sleep 2  # Wait for Redis to be ready
  while true; do
    echo "[entrypoint] Starting Sidekiq..."
    bundle exec sidekiq -e ${RAILS_ENV} -C config/sidekiq.yml
    echo "[entrypoint] Sidekiq exited ($?). Restarting in 5s..."
    sleep 5
  done
}

# Trap signals to gracefully stop all background processes
cleanup() {
  echo "[entrypoint] Shutting down..."
  kill $(jobs -p) 2>/dev/null
  wait
  exit 0
}
trap cleanup SIGTERM SIGINT

# Daily restart at midnight — sleeps until 12:00 AM then exits container
schedule_daily_restart() {
  while true; do
    now=$(date +%s)
    midnight=$(date -d "tomorrow 00:00:00" +%s 2>/dev/null || date -j -v+1d -v0H -v0M -v0S +%s 2>/dev/null)
    sleep_seconds=$((midnight - now))
    echo "[entrypoint] Daily restart scheduled in ${sleep_seconds}s (midnight)"
    sleep ${sleep_seconds}
    echo "[entrypoint] Midnight reached. Restarting container..."
    kill 1
  done
}

# Start Redis and Sidekiq in background with restart loops
start_redis &
start_sidekiq &
schedule_daily_restart &

# Rails is the foreground process (PID 1)
echo "[entrypoint] Starting Rails server..."
exec bin/rails server -b 0.0.0.0 -p 8085 -e ${RAILS_ENV}

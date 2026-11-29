#!/usr/bin/env bash
cores=$(grep -c ^processor /proc/cpuinfo 2>/dev/null || echo 1)
mem_kb=$(awk '/MemTotal/{print $2}' /proc/meminfo 2>/dev/null || echo 0)
if [ "$mem_kb" -lt 2000000 ]; then
  jobs=1
else
  jobs=$cores
fi
echo "cpu=$cores mem_kb=$mem_kb -> using $jobs parallel jobs"
mkdir -p "$HOME/.config/buildbox"
echo "JOBS=$jobs" > "$HOME/.config/buildbox/env"
for i in $(seq 1 3); do
  echo "  compiling module $i/3"; sleep 0.1
done
echo "build finished"

#!/usr/bin/env bash
# Steel HUD — system stats collector.
# Emits one compact JSON line on stdout every $INTERVAL seconds. Quickshell's
# Sys.qml runs this and parses each line. Only numbers/short tokens are emitted
# here (no user strings), so JSON is built with printf without escaping.
set -u

INTERVAL=2        # fast metrics cadence (seconds)
SLOW_EVERY=8      # recompute slow metrics (disk/tailscale/backup) every N ticks

IFACE="$(ip route 2>/dev/null | awk '/^default/{print $5; exit}')"
IFACE="${IFACE:-lo}"

read_cpu() { awk '/^cpu /{idle=$5+$6; tot=0; for(i=2;i<=NF;i++) tot+=$i; print tot, idle}' /proc/stat; }
read_net() { awk -v i="${IFACE}:" '$1==i{print $2, $10}' /proc/net/dev; }

slow() {
  # disk: used + size (bytes) for the mounts we care about
  disk_json=$(df -B1 --output=target,used,size / /mnt/innovation /mnt/samsung 2>/dev/null \
    | tail -n +2 \
    | awk 'BEGIN{printf "{"}
           { t=$1; gsub(/\//,"",t);
             k=(t=="")?"root":((t=="mntinnovation")?"inno":"sam");
             printf "%s\"%s\":{\"u\":%s,\"t\":%s}", (NR>1?",":""), k, $2, $3 }
           END{printf "}"}')
  [ -z "$disk_json" ] && disk_json='{}'

  # tailscale
  local st ip
  st=$(tailscale status --json 2>/dev/null | jq -r '.BackendState // "Unknown"' 2>/dev/null)
  ip=$(tailscale ip -4 2>/dev/null | head -1)
  ts_json=$(printf '{"state":"%s","ip":"%s"}' "${st:-Unknown}" "${ip:-}")

  # last backup run
  local res when
  res=$(systemctl --user show backup.service -p Result --value 2>/dev/null)
  when=$(systemctl --user show backup.service -p ExecMainExitTimestamp --value 2>/dev/null)
  backup_json=$(printf '{"result":"%s","when":"%s"}' "${res:-?}" "${when:-}")
}

prev_cpu=($(read_cpu)); : "${prev_cpu[0]:=0}"; : "${prev_cpu[1]:=0}"
prev_net=($(read_net)); : "${prev_net[0]:=0}"; : "${prev_net[1]:=0}"
disk_json='{}'; ts_json='{}'; backup_json='{}'
slow
tick=0

while true; do
  sleep "$INTERVAL"

  # ── CPU ──
  cur_cpu=($(read_cpu)); : "${cur_cpu[0]:=0}"; : "${cur_cpu[1]:=0}"
  dt=$(( cur_cpu[0] - prev_cpu[0] )); di=$(( cur_cpu[1] - prev_cpu[1] ))
  cpu=0; [ "$dt" -gt 0 ] && cpu=$(awk -v t="$dt" -v i="$di" 'BEGIN{printf "%.1f", (t-i)*100/t}')
  prev_cpu=("${cur_cpu[@]}")

  # ── Network (bytes/sec) ──
  cur_net=($(read_net)); : "${cur_net[0]:=0}"; : "${cur_net[1]:=0}"
  rx=$(( (cur_net[0] - prev_net[0]) / INTERVAL )); [ "$rx" -lt 0 ] && rx=0
  tx=$(( (cur_net[1] - prev_net[1]) / INTERVAL )); [ "$tx" -lt 0 ] && tx=0
  prev_net=("${cur_net[@]}")

  # ── Memory (bytes) ──
  read mt ma < <(awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{print t, a}' /proc/meminfo)
  mu=$(( (mt - ma) * 1024 )); mtb=$(( mt * 1024 ))

  # ── CPU temp (best effort) ──
  ctemp=$(sensors 2>/dev/null | awk -F'[+°]' '/Package id 0|Tctl|Tdie/{print int($2); exit}')
  ctemp=${ctemp:-0}

  # ── GPU (NVIDIA) ──
  IFS=', ' read gu gt gvu gvt gp < <(nvidia-smi \
    --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total,power.draw \
    --format=csv,noheader,nounits 2>/dev/null)
  gu=${gu:-0}; gt=${gt:-0}; gvu=${gvu:-0}; gvt=${gvt:-0}; gp=${gp:-0}

  # ── slow metrics ──
  tick=$(( tick + 1 ))
  [ $(( tick % SLOW_EVERY )) -eq 0 ] && slow

  printf '{"cpu":%s,"cpuTemp":%s,"mem":{"u":%s,"t":%s},"gpu":{"util":%s,"temp":%s,"vu":%s,"vt":%s,"pw":%s},"net":{"rx":%s,"tx":%s},"disk":%s,"ts":%s,"backup":%s}\n' \
    "${cpu:-0}" "${ctemp:-0}" "$mu" "$mtb" \
    "${gu%.*}" "${gt%.*}" "${gvu%.*}" "${gvt%.*}" "${gp%.*}" \
    "$rx" "$tx" "$disk_json" "$ts_json" "$backup_json"
done

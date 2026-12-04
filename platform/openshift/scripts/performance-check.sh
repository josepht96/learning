#!/usr/bin/env bash
# ocp-perf-overview.sh - read-only performance snapshot of an OpenShift cluster and one node.
#
# Usage:   ./ocp-perf-overview.sh [node-name]
# Needs:   oc, logged in with rights to run `oc debug node` (cluster-admin or equivalent)
# Effect:  read-only. Creates one short-lived debug pod on the target node, then removes it.
# Output:  printed to screen and saved to ocp-perf-<node>-<timestamp>.log
# Units:   memory is shown in GiB (binary, 1024^3) throughout
#
# Layout:  Part 1 = what OpenShift shows you (the abstraction)
#          Part 2 = what the Linux host actually sees (the same tools as bare metal)
#
# Every section prints three lines before its data:
#   What   - what the metric measures and where it comes from
#   Impact - how it shows up in application behaviour (latency, throughput, stability)
#   Watch  - what a problem looks like

set -uo pipefail

command -v oc >/dev/null || { echo "oc not found in PATH"; exit 1; }
oc whoami >/dev/null 2>&1 || { echo "Not logged in - run 'oc login' first"; exit 1; }

NODE="${1:-}"
if [[ -z "$NODE" ]]; then
  NODE=$(oc get nodes -l node-role.kubernetes.io/worker -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
  [[ -z "$NODE" ]] && NODE=$(oc get nodes -o jsonpath='{.items[0].metadata.name}')
fi

LOG="ocp-perf-${NODE}-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee "$LOG") 2>&1

hdr()  { printf '\n\033[1;36m=== %s ===\033[0m\n' "$1"; }
# info "what it measures" "how it affects the app" "what a problem looks like"
info() {
  printf '\033[2m  What:   %s\n' "$1"
  printf '  Impact: %s\n' "$2"
  [[ -n "${3:-}" ]] && printf '  Watch:  %s\n' "$3"
  printf '\033[0m\n'
}
try()  { "$@" 2>/dev/null || echo "(not available)"; }
tbl()  { awk '{ for (i = 1; i <= NF; i++) { c[NR, i] = $i; if (length($i) > w[i]) w[i] = length($i) } nf[NR] = NF }
             END { for (r = 1; r <= NR; r++) { l = ""; for (i = 1; i <= nf[r]; i++) l = l sprintf("%-" w[i] "s  ", c[r, i]); sub(/ +$/, "", l); print l } }'; }   # align columns

# Convert Kubernetes quantities (123456Ki, 2048Mi, 4Gi, 1Ti) anywhere in the input to GiB.
gi() {
  awk '{
    for (i = 1; i <= NF; i++) if ($i ~ /^[0-9.]+(Ki|Mi|Gi|Ti)$/) {
      u = substr($i, length($i) - 1); n = $i + 0
      f = (u == "Ki") ? 1/1048576 : (u == "Mi") ? 1/1024 : (u == "Ti") ? 1024 : 1
      $i = sprintf("%.1fGi", n * f)
    }
    print
  }'
}

# Turn two jsonpath maps ({"cpu":"16","memory":"65584556Ki"}) into RESOURCE CAPACITY ALLOCATABLE rows.
join_maps() {
  awk -F: 'NR==FNR { c[$1] = $2; next } { print $1, c[$1], $2 }' \
    <(printf '%s' "$1" | tr -d '{}"' | tr ',' '\n') \
    <(printf '%s' "$2" | tr -d '{}"' | tr ',' '\n')
}

echo "Cluster: $(oc whoami --show-server)"
echo "Node:    $NODE"
echo "Time:    $(date)"

###############################################################################
# PART 1 - The OpenShift view
###############################################################################

hdr "Nodes"
info "Each node's readiness, role, kernel version and container runtime, from the Kubernetes API." \
     "A NotReady node stops receiving new pods and its running pods are evicted after a timeout - capacity drops and workloads restart elsewhere." \
     "Any status other than Ready; workers on different kernel versions (a node mid-upgrade or a failed MachineConfig rollout)."
oc get nodes -o wide

hdr "Live usage by node"
info "CPU (in cores) and memory currently used per node, sampled by the kubelet from cgroup counters and served by the metrics API." \
     "A node near 100% CPU makes every pod on it compete for time (slower responses). Near 100% memory, the kubelet starts evicting pods." \
     "CPU% or MEMORY% consistently above ~80%, or one node far busier than the others (uneven scheduling)."
try oc adm top nodes | gi | tbl

hdr "Top 15 pods by CPU"
info "Current CPU (millicores, 1000m = 1 core) and memory per pod, same source as above." \
     "Shows which workloads are consuming the node. A noisy pod can starve its neighbours if it has no CPU limit." \
     "Unexpected pods near the top; pods whose usage is far above their requests (they're borrowing capacity that isn't guaranteed)."
try oc adm top pods -A --sort-by=cpu | head -16 | gi | tbl

hdr "Machine config pools"
info "Whether each group of nodes has the desired OS configuration (kernel args, files, tuning) applied. Managed by the Machine Config Operator." \
     "A rollout drains and reboots nodes one at a time - capacity is temporarily reduced. A DEGRADED pool means some nodes have different config than intended." \
     "UPDATED=False for a long time, DEGRADED=True, or DEGRADEDMACHINECOUNT above 0."
oc get mcp

hdr "Performance tuning objects"
info "Cluster objects that tune the node OS: PerformanceProfile (isolated CPUs, hugepages, RT kernel), Tuned (sysctls and tuned profiles), KubeletConfig (CPU/topology manager)." \
     "This is the OpenShift equivalent of hand-tuning a bare-metal host. Without it, latency-sensitive pods share cores with everything else and see jitter." \
     "No PerformanceProfile on nodes meant for low-latency work; a Tuned profile that differs between nodes in the same pool."
echo "PerformanceProfiles:"; try oc get performanceprofile
echo; echo "Tuned CRs:"; try oc get tuned -n openshift-cluster-node-tuning-operator
echo; echo "Tuned profile applied per node:"
try oc get profiles.tuned.openshift.io -n openshift-cluster-node-tuning-operator
echo; echo "KubeletConfigs:"; try oc get kubeletconfig

hdr "Node $NODE - capacity vs allocatable"
info "Capacity = total hardware resources. Allocatable = what's left for pods after reserving CPU/memory for the OS and kubelet. Hugepages show up as their own resource." \
     "The scheduler only places pods against allocatable. Too little reserved for the system and the OS itself can be starved; too much and you waste capacity." \
     "Allocatable memory much lower than capacity (large reservations); hugepages-* at 0 on a node expected to provide them."
CAP=$(oc get node "$NODE" -o jsonpath='{.status.capacity}')
ALLOC=$(oc get node "$NODE" -o jsonpath='{.status.allocatable}')
{ echo "RESOURCE CAPACITY ALLOCATABLE"; join_maps "$CAP" "$ALLOC" | sort; } | gi | tbl

hdr "Node $NODE - requested vs limits"
info "Requests = what pods are guaranteed (used for scheduling). Limits = the most they're allowed to use. Shown as a % of allocatable." \
     "Requests near 100% means no new pods fit here even if actual usage is low. Limits well above 100% (overcommit) means pods can collide if they all get busy at once - CPU gets throttled, memory gets OOM-killed." \
     "Memory limits far above 100%; requests much higher than actual usage from 'oc adm top' (over-provisioned, wasted capacity)."
oc describe node "$NODE" | sed -n '/Allocated resources:/,/Events:/p' | sed '$d' | gi

hdr "Guaranteed QoS pods on $NODE"
info "Pods whose CPU and memory requests equal their limits. Only these can be given exclusive CPU cores by the CPU Manager (static policy)." \
     "Exclusive cores mean no other process is scheduled on them - the most predictable latency a pod can get. Burstable and BestEffort pods share cores and are evicted first under memory pressure." \
     "Latency-sensitive workloads that are NOT in this list (they're sharing cores)."
oc get pods -A --field-selector spec.nodeName="$NODE" \
  -o custom-columns='NAMESPACE:.metadata.namespace,NAME:.metadata.name,QOS:.status.qosClass' \
  | awk 'NR==1 || /Guaranteed/' | tbl

hdr "Low-latency networking / timing operators"
info "SR-IOV gives a pod a slice of a physical NIC directly, bypassing the overlay network. PTP keeps the node clock synchronized to sub-microsecond accuracy." \
     "Without SR-IOV, pod traffic goes through OVN (extra hops and latency). Without PTP, timestamps across systems drift - a compliance problem for trading systems." \
     "Not installed on clusters that run latency-sensitive or timestamp-regulated workloads."
echo "SR-IOV node states:"; try oc get sriovnetworknodestates -n openshift-sriov-network-operator
echo; echo "PTP configs:"; try oc get ptpconfig -A

###############################################################################
# PART 2 - The host view (runs inside `oc debug node` -> chroot /host)
###############################################################################

read -r -d '' NODE_SCRIPT <<'EOS'
sec()  { printf '\n\033[1;33m--- %s ---\033[0m\n' "$1"; }
info() {
  printf '\033[2m  What:   %s\n' "$1"
  printf '  Impact: %s\n' "$2"
  [ -n "${3:-}" ] && printf '  Watch:  %s\n' "$3"
  printf '\033[0m\n'
}
row()  { printf '  %-26s %s\n' "$1" "$2"; }
tbl()  { awk '{ for (i = 1; i <= NF; i++) { c[NR, i] = $i; if (length($i) > w[i]) w[i] = length($i) } nf[NR] = NF }
             END { for (r = 1; r <= NR; r++) { l = ""; for (i = 1; i <= nf[r]; i++) l = l sprintf("%-" w[i] "s  ", c[r, i]); sub(/ +$/, "", l); print l } }'; }   # align columns
mem()  { awk -v f="$1:" '$1 == f { print $2 }' /proc/meminfo; }             # kB (counts for HugePages_*)
kgi()  { awk -v k="${1:-0}" 'BEGIN { printf "%.2f GiB", k / 1048576 }'; }    # kB -> GiB
bgi()  { awk -v b="${1:-0}" 'BEGIN { printf "%.2f GiB", b / 1073741824 }'; } # bytes -> GiB

ISO=$(cat /sys/devices/system/cpu/isolated 2>/dev/null)
HP_TOTAL=$(mem HugePages_Total); HP_FREE=$(mem HugePages_Free); HP_SIZE=$(mem Hugepagesize)
MT=$(mem MemTotal); MA=$(mem MemAvailable)

sec "Summary"
info "Headline facts about this host, read directly from the kernel (/proc, /sys)." \
     "Load average above the CPU count means threads are waiting for a CPU - every request takes longer. Low available memory leads to reclaim, then OOM kills." \
     "Load avg > logical CPUs; memory available < ~10%; any swap configured."
row "Hostname"              "$(hostname)"
row "Kernel"                "$(uname -r)$(uname -r | grep -q rt && echo '  (real-time)')"
row "OS image"              "$(rpm-ostree status --booted 2>/dev/null | awk '/Version:/ { print $2; exit }')"
row "Uptime"                "$(uptime -p 2>/dev/null)"
row "Load avg (1/5/15 min)" "$(cut -d' ' -f1-3 /proc/loadavg)  on $(nproc --all) logical CPUs"
row "Isolated CPUs"         "${ISO:-none}"
row "Memory total"          "$(kgi "$MT")"
row "Memory available"      "$(kgi "$MA")  ($(awk -v a="$MA" -v t="$MT" 'BEGIN { printf "%.0f", 100 * a / t }')%)"
row "Hugepages"             "${HP_TOTAL} x $(kgi "$HP_SIZE") = $(kgi $((HP_TOTAL * HP_SIZE)))  (free: $(kgi $((HP_FREE * HP_SIZE))))"
row "Swap"                  "$(kgi "$(mem SwapTotal)") total"

sec "CPU topology"
info "Sockets, physical cores per socket, hardware threads per core, NUMA nodes. The CPU governor controls frequency scaling." \
     "Two threads on one core share its execution units, so a busy sibling slows a latency-critical thread. A power-saving governor lowers clock speed and adds wake-up latency." \
     "Threads per core = 2 on a low-latency node without whole-core isolation; governor 'powersave' instead of 'performance'."
lscpu | grep -E 'Model name|^CPU\(s\)|Thread|Core\(s\)|Socket|NUMA' | sed 's/^/  /'
row "CPU governor (cpu0)" "$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || echo n/a)"

sec "Kernel boot args relevant to latency"
info "Kernel parameters set at boot. isolcpus/nohz_full keep the OS scheduler and timer ticks off chosen cores; hugepages reserves large pages; idle/pstate settings stop CPUs entering deep sleep." \
     "These decide whether an application core is ever interrupted by the OS. Each interruption is a latency spike (jitter)." \
     "Nothing listed on a node that's supposed to be tuned - the PerformanceProfile or MachineConfig didn't apply."
tr ' ' '\n' < /proc/cmdline | grep -E 'isolcpus|nohz|rcu_nocbs|hugepage|cpu_affinity|intel_pstate|idle|skew_tick|tsc' \
  | sed 's/^/  /' || echo "  (none - default tuning)"

sec "vmstat - 5 samples, 1s apart (memory columns in GiB)"
info "A system-wide snapshot each second. r = threads ready to run; b = blocked on IO; swap/free/buff/cache = memory; si/so = swapping; bi/bo = disk blocks in/out; in/cs = interrupts and context switches; us/sy/id/wa/st = CPU time split (user, kernel, idle, IO wait, stolen)." \
     "r above the CPU count = CPU saturation (queuing). Any si/so = memory being paged to disk (huge latency). High wa = app waiting on storage. High cs = threads thrashing between CPUs. st > 0 = the hypervisor is taking CPU away." \
     "Ignore the first row (average since boot). Then: r > CPU count, si/so not 0, wa > ~5%, st > 0."
vmstat -w 1 5 | awk '
  NR == 1 { next }
  NR == 2 { $3 = "swap_GiB"; $4 = "free_GiB"; $5 = "buff_GiB"; $6 = "cache_GiB"; print; next }
  { for (i = 3; i <= 6; i++) $i = sprintf("%.2f", $i / 1048576); print }' | tbl

sec "Per-CPU busy % over 1s"
info "How busy each logical CPU was over one second, computed from /proc/stat counters exactly the way top does. Each # = 10%." \
     "An average can hide one pegged CPU - a single-threaded app limited by that one core, or an interrupt storm landing on one CPU." \
     "One CPU near 100% while others idle; on a tuned node, isolated CPUs showing random activity (something is leaking onto them)."
a=$(grep '^cpu[0-9]' /proc/stat); sleep 1; b=$(grep '^cpu[0-9]' /proc/stat)
paste <(echo "$a") <(echo "$b") | awk '{
  n = NF / 2; t1 = 0; t2 = 0
  for (i = 2; i <= 9; i++) { t1 += $i; t2 += $(n + i) }
  di = ($(n + 5) + $(n + 6)) - ($5 + $6); dt = t2 - t1
  p = (dt > 0 ? 100 * (dt - di) / dt : 0)
  bar = ""; for (j = 0; j < int(p / 10 + 0.5); j++) bar = bar "#"
  printf "%-6s %5.1f%% %-10s\n", $1, p, bar
}' | (column -c 120 2>/dev/null || cat)

sec "Top processes by CPU (memory in GiB)"
info "The busiest processes right now. %CPU can exceed 100% for multi-threaded processes (100% = one full core). RES = physical memory in use." \
     "Identifies what is consuming the node, including non-pod processes (kubelet, CRI-O, OVN) that compete with applications." \
     "System daemons near the top; a process whose RES keeps growing between runs (possible memory leak)."
top -b -n 1 -E g -e g -o %CPU -w 140 2>/dev/null | sed -n '1,5p;7,22p' \
  || top -b -n 1 -o %CPU | head -22

sec "Memory breakdown (GiB)"
info "Where RAM is going, from /proc/meminfo. MemAvailable = what apps could get without swapping. Cached/Buffers = file data kept in RAM (reclaimable). AnonPages = app heap/stack. Dirty = written data not yet flushed to disk." \
     "When MemAvailable runs low, the kernel reclaims cache (slower file IO), then kills processes. Large Dirty values can stall writes when they're flushed all at once." \
     "MemAvailable < ~10% of MemTotal; Dirty in the GiBs; low MemFree alone is normal - it's cache."
{
  echo "FIELD GiB"
  for f in MemTotal MemFree MemAvailable Buffers Cached AnonPages Shmem Dirty SwapTotal SwapFree; do
    printf '%s %.2f\n' "$f" "$(awk -v k="$(mem $f)" 'BEGIN { print k / 1048576 }')"
  done
} | tbl | sed 's/^/  /'

sec "Memory per NUMA node (GiB)"
info "Free memory on each NUMA node. Each socket has its own local memory; reaching another socket's memory is slower." \
     "If a pinned app's local NUMA node runs out, its memory comes from the remote node - every access gets slower." \
     "One node much lower on free memory than the others; hugepages exhausted on the node your latency-critical pods use."
{
  echo "NODE TOTAL_GiB FREE_GiB HUGEPAGES_FREE"
  for n in /sys/devices/system/node/node*; do
    [ -d "$n" ] || continue
    awk -v node="$(basename "$n")" '
      $3 == "MemTotal:"       { t = $4 }
      $3 == "MemFree:"        { f = $4 }
      $3 == "HugePages_Free:" { h = $4 }
      END { printf "%s %.2f %.2f %s\n", node, t / 1048576, f / 1048576, h }' "$n/meminfo"
  done
} | tbl | sed 's/^/  /'

sec "Pressure stall information (PSI)"
info "The % of time tasks were stalled waiting for CPU, memory or IO, averaged over 10s, 60s and 300s. some = at least one task waiting; full = all non-idle tasks waiting at once." \
     "The most direct measure of 'is resource contention slowing work down'. Rising memory pressure comes before OOM kills; IO pressure means apps are blocked on disk." \
     "Anything consistently above a few % at 10s; any non-zero 'full' value for memory or io."
{
  echo "RESOURCE some_10s some_60s some_300s full_10s"
  for r in cpu memory io; do
    f=/proc/pressure/$r; [ -r "$f" ] || continue
    awk -v r="$r" '
      /^some/ { split($2, a, "="); split($3, b, "="); split($4, c, "=") }
      /^full/ { split($2, d, "="); full = d[2] }
      END { printf "%s %s %s %s %s\n", r, a[2], b[2], c[2], (full == "" ? "-" : full) }' "$f"
  done
} | tbl | sed 's/^/  /'

sec "Key sysctls"
info "Runtime kernel settings. swappiness = eagerness to swap; dirty_ratio = how much unflushed data before writes block; numa_balancing = kernel moving memory between NUMA nodes; busy_poll = spin on sockets instead of sleeping; netdev_max_backlog/rmem_max = network receive buffering." \
     "numa_balancing migrates pages in the background (latency spikes for pinned apps). Small network buffers drop packets under bursts. busy_poll trades CPU for lower network latency." \
     "numa_balancing = 1 on a low-latency node; default buffer sizes on high-throughput network nodes."
sysctl vm.swappiness vm.dirty_ratio kernel.numa_balancing kernel.sched_rt_runtime_us \
       net.core.busy_poll net.core.netdev_max_backlog net.core.rmem_max 2>/dev/null \
  | awk -F' = ' '{ printf "  %-30s %s\n", $1, $2 }'

sec "Kubelet CPU / topology manager"
info "How the kubelet hands out CPUs. The 'static' policy gives Guaranteed pods with whole-number CPU requests exclusive cores, removed from the shared pool. Topology manager aligns CPUs, memory and devices on the same NUMA node." \
     "Exclusive cores = no other container runs there = predictable latency. With policy 'none', every container shares every core." \
     "Policy 'none' on a node meant for low-latency pods; latency-critical containers missing from the exclusive list."
if [ -r /etc/kubernetes/kubelet.conf ]; then
  grep -E 'cpuManagerPolicy|topologyManagerPolicy|memoryManagerPolicy|reservedSystemCPUs' /etc/kubernetes/kubelet.conf \
    | tr -d '",' | sed 's/^ */  /'
else
  echo "  (kubelet.conf not found)"
fi
ST=/var/lib/kubelet/cpu_manager_state
if [ -r "$ST" ]; then
  row "CPU manager policy"   "$(grep -o '"policyName":"[^"]*"' "$ST" | cut -d'"' -f4)"
  row "Shared pool CPUs"     "$(grep -o '"defaultCpuSet":"[^"]*"' "$ST" | cut -d'"' -f4)"
  EXCL=$(sed 's/"defaultCpuSet":"[^"]*"//' "$ST" | grep -o '"[^"]*":"[0-9][0-9,-]*"' | grep -v checksum)
  row "Exclusive assignments" "$( [ -n "$EXCL" ] && echo "$EXCL" | wc -l || echo 0 ) container(s)"
  [ -n "$EXCL" ] && echo "$EXCL" | tr -d '"' | sed 's/:/  ->  CPUs /; s/^/    /'
fi

sec "cgroup v2 - all pods combined"
info "Kernel accounting for every pod on the node together (kubepods.slice). This is the raw data the kubelet and metrics API read. Throttled periods = times a container hit its CPU limit and was paused until the next 100ms window." \
     "CPU throttling adds latency even when the node has idle CPU - the container is capped, not the node. Memory pressure here leads to OOM kills inside pods." \
     "Throttled periods climbing between runs (CPU limits too tight); memory in use close to the limit."
CG=/sys/fs/cgroup/kubepods.slice
if [ -d "$CG" ]; then
  MAX=$(cat "$CG/memory.max")
  row "Memory in use"         "$(bgi "$(cat "$CG/memory.current")")"
  row "Memory limit"          "$( [ "$MAX" = max ] && echo unlimited || bgi "$MAX")"
  row "CPU time used"         "$(awk '/^usage_usec/ { printf "%.1f CPU-hours since boot", $2 / 3.6e9 }' "$CG/cpu.stat")"
  row "Throttled periods"     "$(awk '/^nr_throttled/ { print $2 }' "$CG/cpu.stat")"
  row "CPU pressure (10s)"    "$(awk '/^some/ { split($2, a, "="); print a[2] "%" }' "$CG/cpu.pressure" 2>/dev/null)"
  row "Memory pressure (10s)" "$(awk '/^some/ { split($2, a, "="); print a[2] "%" }' "$CG/memory.pressure" 2>/dev/null)"
else
  echo "  (kubepods.slice not found - cgroup v1 or different layout)"
fi

sec "Network - physical NICs"
info "Traffic and error counters for each physical NIC since boot (OVN's br-ex bridge sits on top of one of these). RX_DROPPED = packets the host couldn't accept, usually because buffers were full." \
     "Dropped packets mean TCP retransmits (latency spikes, lower throughput) or lost market-data-style UDP packets. Speed/MTU mismatches cap throughput or cause fragmentation." \
     "RX_DROPPED or RX_ERRORS growing between runs; speed lower than the NIC's rating; MTU different from the rest of the network."
{
  echo "NIC SPEED_Mb/s MTU RX_GiB TX_GiB RX_DROPPED RX_ERRORS"
  for i in /sys/class/net/*; do
    [ -e "$i/device" ] || continue
    s=$i/statistics
    awk -v n="$(basename "$i")" -v sp="$(cat "$i/speed" 2>/dev/null || echo ?)" -v mtu="$(cat "$i/mtu")" \
        -v rx="$(cat "$s/rx_bytes")" -v tx="$(cat "$s/tx_bytes")" \
        -v dr="$(cat "$s/rx_dropped")" -v er="$(cat "$s/rx_errors")" \
        'BEGIN { printf "%s %s %s %.2f %.2f %s %s\n", n, sp, mtu, rx / 1073741824, tx / 1073741824, dr, er }'
  done
} | tbl | sed 's/^/  /'

echo
info "Ring buffers = how many packets the NIC can queue before the kernel picks them up (current/max). Interrupt coalescing = how long the NIC waits to batch packets before interrupting the CPU." \
     "Small rings drop packets during bursts. More coalescing = fewer interrupts and better throughput, but each packet waits longer (added latency). Low-latency setups use minimal coalescing; throughput setups use more." \
     "Current rings well below max on a node seeing drops; adaptive coalescing on for latency-critical traffic."
for i in /sys/class/net/*; do
  [ -e "$i/device" ] || continue
  nic=$(basename "$i")
  rings=$(ethtool -g "$nic" 2>/dev/null | awk '
    /maximums/ { m = 1; c = 0 } /Current/ { c = 1; m = 0 }
    /^RX:/ { if (m) rm = $2; if (c) rc = $2 } /^TX:/ { if (m) tm = $2; if (c) tc = $2 }
    END { if (rc != "") printf "rx %s/%s  tx %s/%s", rc, rm, tc, tm }')
  coal=$(ethtool -c "$nic" 2>/dev/null | awk -F': *' '
    /^rx-usecs:/ { r = $2 } /^tx-usecs:/ { t = $2 } /^Adaptive RX/ { a = $0 }
    END { if (r != "") printf "rx-usecs %s  tx-usecs %s  %s", r, t, a }')
  row "$nic rings" "${rings:-n/a}"
  row "$nic coalescing" "${coal:-n/a}"
done

echo
info "Socket counts by state (ss -s), and which CPUs handle hardware interrupts by default (hex bitmask, each bit = one CPU)." \
     "Thousands of TCP sockets in timewait suggest connection churn (apps not reusing connections). Interrupts landing on application cores interrupt the app." \
     "Very high timewait or orphaned counts; on a tuned node, the IRQ mask including isolated CPUs."
ss -s | sed 's/^/  /'
row "Default IRQ affinity mask" "$(cat /proc/irq/default_smp_affinity)"
EOS

hdr "Host view of $NODE (oc debug node -> chroot /host)"
info "The same Linux tools you'd use on bare metal, run on the node's host OS through a temporary privileged debug pod." \
     "Everything OpenShift reports above comes from these kernel counters - this is the layer underneath the abstraction." \
     "First run may take a moment while the support-tools image is pulled."
B64=$(printf '%s\n' "$NODE_SCRIPT" | base64 | tr -d '\n')
oc debug "node/$NODE" -q -- chroot /host bash -c "echo $B64 | base64 -d | bash"

hdr "Done"
echo "Saved to $LOG"
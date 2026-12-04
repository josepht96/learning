#!/usr/bin/env bash
# ocp-perf-overview.sh - read-only performance snapshot of an OpenShift cluster and one node.
#
# Usage:   ./ocp-perf-overview.sh [node-name]
# Needs:   oc, logged in with rights to run `oc debug node` (cluster-admin or equivalent)
# Effect:  read-only. Creates one short-lived debug pod on the target node, then removes it.
# Output:  printed to screen and saved to ocp-perf-<node>-<timestamp>.log
#
# Layout:  Part 1 = what OpenShift shows you (the abstraction)
#          Part 2 = what the Linux host actually sees (the same tools as bare metal)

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
note() { printf '\033[2m# %s\033[0m\n' "$1"; }
try()  { "$@" 2>/dev/null || echo "(not available)"; }

echo "Cluster: $(oc whoami --show-server)   Node: $NODE   Time: $(date)"

###############################################################################
# PART 1 - The OpenShift view
###############################################################################

hdr "Nodes"
note "Look for NotReady nodes, mismatched kernel versions, roles"
oc get nodes -o wide

hdr "Live usage (metrics API - fed by cgroup stats via kubelet)"
note "This is the abstracted version of top: per-node and per-pod CPU/memory"
try oc adm top nodes
echo
try oc adm top pods -A --sort-by=cpu | head -15

hdr "Machine config pools"
note "UPDATING/DEGRADED here means node config (kernel args, tuning) is mid-rollout"
oc get mcp

hdr "Performance tuning objects"
note "PerformanceProfile = isolated CPUs, hugepages, RT kernel. Tuned = sysctl/tuned profiles"
echo "PerformanceProfiles:"; try oc get performanceprofile
echo; echo "Tuned CRs:"; try oc get tuned -n openshift-cluster-node-tuning-operator
echo; echo "Tuned profile applied per node:"
try oc get profiles.tuned.openshift.io -n openshift-cluster-node-tuning-operator
echo; echo "KubeletConfigs:"; try oc get kubeletconfig

hdr "Node $NODE - capacity vs allocatable"
note "Allocatable = what pods can request after system reservations. Hugepages appear as resources"
oc get node "$NODE" -o jsonpath='{"capacity:    "}{.status.capacity}{"\nallocatable: "}{.status.allocatable}{"\n"}'

hdr "Node $NODE - requests/limits summary"
oc describe node "$NODE" | sed -n '/Allocated resources:/,/Events:/p' | head -20

hdr "Guaranteed QoS pods on $NODE"
note "Only Guaranteed pods (requests == limits, whole CPUs) get exclusive cores from CPU Manager"
oc get pods -A --field-selector spec.nodeName="$NODE" \
  -o custom-columns='NAMESPACE:.metadata.namespace,NAME:.metadata.name,QOS:.status.qosClass' \
  | awk 'NR==1 || /Guaranteed/'

hdr "Low-latency networking / timing operators"
echo "SR-IOV node states:"; try oc get sriovnetworknodestates -n openshift-sriov-network-operator
echo; echo "PTP configs:"; try oc get ptpconfig -A

###############################################################################
# PART 2 - The host view (runs inside `oc debug node` -> chroot /host)
###############################################################################

read -r -d '' NODE_SCRIPT <<'EOS'
sec()  { printf '\n\033[1;33m--- %s ---\033[0m\n' "$1"; }
note() { printf '\033[2m# %s\033[0m\n' "$1"; }

sec "OS and kernel"
note "RHCOS is an immutable image; '-rt' in the kernel name = real-time kernel"
uname -r
rpm-ostree status 2>/dev/null | head -8
uptime

sec "CPU topology"
lscpu | grep -E 'Model name|^CPU\(s\)|Thread|Core\(s\)|Socket|NUMA'
echo "Isolated CPUs (kernel): $(cat /sys/devices/system/cpu/isolated 2>/dev/null || echo none)"
echo "Governor (cpu0):        $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || echo n/a)"

sec "Kernel boot args relevant to latency"
note "Set by PerformanceProfile / MachineConfig kernelArguments"
tr ' ' '\n' < /proc/cmdline | grep -E 'isolcpus|nohz|rcu_nocbs|hugepage|cpu_affinity|intel_pstate|idle|skew_tick|tsc' || echo "(none - default tuning)"

sec "vmstat 1 5  (first row = average since boot; ignore it)"
note "r = runnable threads (vs CPU count), si/so = swapping, wa = waiting on IO, st = stolen by hypervisor"
vmstat 1 5

sec "Per-CPU busy % over 1s (computed from /proc/stat deltas - same method top uses)"
note "On a tuned node, isolated cores should be idle or pinned to one busy workload"
a=$(grep '^cpu[0-9]' /proc/stat); sleep 1; b=$(grep '^cpu[0-9]' /proc/stat)
paste <(echo "$a") <(echo "$b") | awk '{
  n = NF/2; t1 = 0; t2 = 0
  for (i = 2; i <= 9; i++) { t1 += $i; t2 += $(n+i) }
  di = ($(n+5) + $(n+6)) - ($5 + $6); dt = t2 - t1
  printf "%-6s %5.1f%%\n", $1, (dt > 0 ? 100 * (dt - di) / dt : 0)
}' | (column -c 110 2>/dev/null || cat)

sec "Top processes by CPU"
top -b -n 1 -o %CPU | head -17

sec "Memory"
note "Judge by 'available', not 'free' - Linux uses spare RAM as page cache"
free -h
grep -E 'MemAvailable|^Cached|Dirty|SwapTotal|HugePages_Total|HugePages_Free|Hugepagesize' /proc/meminfo
echo "Swap devices: $(swapon --show --noheadings 2>/dev/null | wc -l)  (OCP nodes normally run without swap)"

sec "NUMA memory per node"
for n in /sys/devices/system/node/node*; do
  [[ -d $n ]] || continue
  printf '%s: ' "$(basename "$n")"
  grep -E 'MemFree|HugePages_Free' "$n/meminfo" | awk '{printf "%s %s %s  ", $3, $4, $5}'
  echo
done

sec "Pressure stall information (PSI)"
note "avg10 = % of the last 10s that tasks were stalled waiting on this resource"
for r in cpu memory io; do printf '%-7s %s\n' "$r" "$(head -1 /proc/pressure/$r 2>/dev/null || echo n/a)"; done

sec "Key sysctls"
sysctl vm.swappiness vm.dirty_ratio kernel.numa_balancing kernel.sched_rt_runtime_us \
       net.core.busy_poll net.core.netdev_max_backlog net.core.rmem_max 2>/dev/null

sec "Kubelet CPU / topology manager"
note "static policy + Guaranteed pod = exclusive cores; state file shows which cores were handed out"
grep -E '"?(cpuManagerPolicy|topologyManagerPolicy|memoryManagerPolicy|reservedSystemCPUs)"?' /etc/kubernetes/kubelet.conf 2>/dev/null || echo "(kubelet.conf not found)"
echo "cpu_manager_state: $(cat /var/lib/kubelet/cpu_manager_state 2>/dev/null || echo n/a)"

sec "cgroup v2 - all pods combined (what metrics-server ultimately reads)"
cg=/sys/fs/cgroup/kubepods.slice
if [[ -d $cg ]]; then
  echo "memory.current: $(numfmt --to=iec "$(cat $cg/memory.current)" 2>/dev/null || cat $cg/memory.current)"
  echo "memory.max:     $(cat $cg/memory.max)"
  echo "cpu.stat:"; sed 's/^/  /' $cg/cpu.stat
  echo "cpu pressure:   $(head -1 $cg/cpu.pressure 2>/dev/null)"
else
  echo "(kubepods.slice not found - cgroup v1 or different layout)"
fi

sec "Network"
note "Physical NICs only (OVN's br-ex bridge sits on top of one of these)"
for i in /sys/class/net/*; do
  [[ -e $i/device ]] || continue
  nic=$(basename "$i")
  echo ">> $nic  speed=$(cat "$i/speed" 2>/dev/null)Mb/s  mtu=$(cat "$i/mtu")"
  ip -s link show "$nic" | sed -n '3,6p'
  echo "   ring buffers:"; ethtool -g "$nic" 2>/dev/null | sed -n '/Current/,$p' | sed 's/^/     /'
  echo "   coalescing:";   ethtool -c "$nic" 2>/dev/null | grep -E 'rx-usecs:|tx-usecs:|Adaptive' | sed 's/^/     /'
done
echo; ss -s
echo "Default IRQ affinity mask: $(cat /proc/irq/default_smp_affinity)"
EOS

hdr "Host view of $NODE (oc debug node -> chroot /host)"
note "Starting a debug pod; first run may take a moment to pull the support-tools image"
B64=$(printf '%s\n' "$NODE_SCRIPT" | base64 | tr -d '\n')
oc debug "node/$NODE" -q -- chroot /host bash -c "echo $B64 | base64 -d | bash"

hdr "Done"
echo "Saved to $LOG"
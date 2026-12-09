#!/bin/busybox sh
echo "=== K54 init start ==="
/bin/busybox --install -s /bin
export PATH=/bin
mount -t proc proc /proc; mount -t sysfs sysfs /sys
echo "=== K54-ALL-INIT ==="; cat /proc/version
echo "cmdline: $(cat /proc/cmdline)"
FAIL=0
for m in berryfetcher_kernel berry_trig_all berry_m_virtkrn_obs berry_symdump berry_lkvm; do
  insmod /m/$m.ko; rc=$?; echo "INSMOD $m rc=$rc"; [ $rc -eq 0 ] || FAIL=$((FAIL+1))
done
echo "=== lsmod ==="; cat /proc/modules
echo "=== bfkrt_syms (head) ==="; head -5 /proc/bfkrt_syms 2>&1
echo "=== bfkrt_lkvm ==="; head -10 /proc/bfkrt_lkvm 2>&1
echo "=== taint=$(cat /proc/sys/kernel/tainted) ==="
for m in berry_lkvm berry_symdump berry_m_virtkrn_obs berry_trig_all berryfetcher_kernel; do
  rmmod $m; rc=$?; echo "RMMOD $m rc=$rc"; [ $rc -eq 0 ] || FAIL=$((FAIL+1))
done
echo "=== K54-ALL-DONE fail=$FAIL ==="
poweroff -f

#!/system/bin/sh
# lkvm: Image 5.4.210 sig-off (CI 2cc1446d3) + kelima modul berry, init busybox statis
export HOME=/data/local/tmp
ulimit -l unlimited 2>/dev/null
K=/data/local/tmp/k54
rm -rf $K/rd2 && mkdir -p $K/rd2/bin $K/rd2/m $K/rd2/proc $K/rd2/sys $K/rd2/dev && cd $K/rd2 || exit 1
mknod dev/console c 5 1; mknod dev/null c 1 3
cp $K/busybox bin/busybox && chmod 755 bin/busybox
cp $K/init_all.sh init && chmod 755 init
cp $K/*.ko m/
find . | toybox cpio -o -H newc | gzip -9 > $K/initramfs_54all.cpio.gz
LOG=$K/lkvm_54all.log
echo "[launcher] all-modules uid=$(id -u) $(date)" > $LOG
timeout 180 /data/local/tmp/kvm/lkvm run \
  --kernel $K/Image_sigoff_2cc1446 --initrd $K/initramfs_54all.cpio.gz \
  -m 1024 -c 2 --console serial --name vxtux-k54all \
  -p 'print-fatal-signals=1 8250.nr_uarts=4 console=ttyS0 earlycon rdinit=/init panic=1 loglevel=7' >> $LOG 2>&1
echo "[launcher] lkvm rc=$?" >> $LOG

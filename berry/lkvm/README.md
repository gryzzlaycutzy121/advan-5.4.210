# Uji kernel 5.4.210 di lkvm (tanpa flash)

Image hasil CI (`build-5.4.210-sigoff`) di-boot sebagai **guest kvmtool (lkvm)**
di atas kernel stok Advan Tab VX Lite (host = HP sendiri, `/dev/kvm`, root
Magisk). Partisi boot tidak disentuh sama sekali.

## Berkas

| berkas | peran |
|---|---|
| `guest_all.sh` | launcher di HP: rakit initramfs (busybox statis + 5 modul berry), jalankan `lkvm run` |
| `init_all.sh` | `/init` guest: insmod 5 modul berry, baca `/proc/bfkrt_*`, rmmod, `poweroff -f` |

## Pakai

```sh
K=/data/local/tmp/k54            # milik root
adb push Image                   /data/local/tmp/k54up/Image_sigoff_2cc1446
adb push bfkrt_ko/*.ko           /data/local/tmp/k54up/
adb push busybox (aarch64 static) init_all.sh guest_all.sh /data/local/tmp/k54up/
adb shell su -c "cp /data/local/tmp/k54up/* $K/ && sh $K/guest_all.sh"
adb shell su -c "cat $K/lkvm_54all.log"
```

Lulus bila log memuat `INSMOD ... rc=0` x5, `RMMOD ... rc=0` x5,
`=== K54-ALL-DONE fail=0 ===`, lalu `reboot: Power down` dan
`KVM session ended normally`.

## Catatan penting

- **`8250.nr_uarts=4` wajib di cmdline.** Config stok memakai
  `CONFIG_SERIAL_8250_RUNTIME_UARTS=0`, jadi tanpa parameter ini `of_serial`
  gagal `-28` (ENOSPC) di UART 16550 lkvm, konsol `ttyS0` tidak ada, dan output
  userspace hilang (`unable to open an initial console`). Config kernel tidak
  diubah demi parity dengan stok.
- `DEVTMPFS` mati di stok (Android memakai ueventd) — initramfs harus membawa
  `/dev/console` (c 5 1) sendiri.
- Peringatan `virtio-net device was not detected` normal: config stok tanpa
  VIRTIO_*.

## Temuan dari uji ini (2026-12-09)

Image CI `2cc1446d3` boot sampai `/init` dan 3 modul berry lolos, tetapi
**init busybox mati SIGSEGV** (`exitcode=0x0000000b`, `pc=vdso+0x5f4`,
`lr=vdso+0x5ec`) begitu proses kembali dari signal handler (SIGCHLD).
Penyebab: `vdso_offset_sigtramp` dipaku `0x05ec` (layout vDSO stok) lewat
`include/generated/vdso-offsets.h` yang ikut di-commit + rule tanpa `FORCE`,
sedangkan `__kernel_rt_sigreturn` di vDSO clang-12 kita ada di `0x694`.
Di HP sungguhan ini berarti setiap proses ber-signal handler (init, ueventd,
zygote) crash. Perbaikan: header generated tidak lagi di-track, `FORCE`
dikembalikan, fallback hardcode diganti `#error`, dan CI menggagalkan build
bila offset header != `nm vdso.so.dbg`.

## Hasil uji ulang

| build CI | hasil lkvm |
|---|---|
| `2cc1446d3` | boot OK, 3 modul OK; init busybox SIGSEGV (bug vDSO di atas) |
| `d676385e2` | CI: `VDSO_sigtramp nm=0x694 header=0x694`. Boot OK, init busybox jalan normal (tanpa SIGSEGV), `berryfetcher_kernel`, `berry_trig_all`, `berry_m_virtkrn_obs`, `berry_lkvm` insmod/rmmod rc=0 (`berry_lkvm`: run_probe=ok vm_probe=ok). `berry_symdump` insmod rc=38 (ENOSYS) |
| `c276d5c04` | perbaikan resolver kprobe (`bf_kln` diambil dari `kln_kp.addr` setelah register; dulu hanya di pre_handler yang tak pernah terpanggil -> selalu NULL). CI sukses; **belum diuji di lkvm** (tablet terputus) |

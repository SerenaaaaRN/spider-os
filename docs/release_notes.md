# Catatan Rilis SpiderOS 1.0

| Item | Nilai |
|---|---|
| Versi | 1.0 |
| Tanggal rilis | 2026-11-24 |
| Nama ISO | `spideros-v1.iso` |
| Ukuran | 1.930.952.704 byte (~1,80 GiB) |
| SHA-256 | `8eac0f45a948f01c671dbac81e5654153ed3c4d58c28173cc74df9a4965a74ca` |
| Basis | Debian 13 (trixie), kernel `6.12.118+deb13-amd64` |
| Desktop | XFCE 4.20 dengan LightDM |
| Arsitektur | amd64 (x86-64), ISO hybrid untuk BIOS dan UEFI |

## Isi paket utama

- Browser: `firefox-esr`
- Media: `vlc`, `mpv`, `audacious`
- Komik: `mcomix` (mendukung CBZ/CBR, cover, bookmark, posisi halaman terakhir)
- Game: `gnome-mines`, `gnome-sudoku`, `bastet`, `nethack-console`
- Desktop: plugin Whisker Menu, pulseaudio, power manager, notifikasi, screenshot, task manager, archive plugin, mousepad, ristretto, file-roller
- Sistem: Network Manager, PulseAudio, pavucontrol, LightDM, gvfs, dbus-x11, ufw
- Alat: htop, git, curl, wget, nano, sudo
- Firmware: paket firmware Linux, Intel, Realtek, Atheros, Broadcom, AMD, dan mikrokode
- Tema: Arc, Papirus, Noto Sans, Fira Code

## Fitur tema

- Wallpaper, layar login, dan splash Plymouth bergaya jaring laba-laba
- Boot loader ISOLINUX dan GRUB memakai palet Spider-Sense
- Terminal XFCE, prompt bash, dan `os-release` memakai palet yang sama
- Enam aset visual final: `wallpaper.png`, `login.png`, `logo.png`, `grub-bg.png`, `isolinux-splash.png`, `spideros-logo-small.png`

## Spider-Sense

- Ditulis dalam Rust, std-only, tanpa dependency eksternal
- Membaca dan mem-parsing `/proc` secara manual
- Sampler CPU dengan perhitungan delta, renderer ANSI real-time
- Status Tenang, Waspada, dan BAHAYA berdasarkan pemakaian CPU/RAM
- Opsi: `--once`, `--watch`, `--no-color`, `--help`, `--version`
- 15 unit test lulus
- Dikompilasi di dalam chroot saat build oleh hook `0400`, lalu toolchain dibuang agar tidak ikut ISO

## Akun dan keamanan

Target pengguna: **penggemar Spider-Man / pengguna muda**.

| Akun | Kata sandi | Hak akses |
|---|---|---|
| `spider` | `live` | User harian, auto-login, **tanpa sudo** |
| `admin` | `admin123` | Anggota grup `sudo`, `audio`, `video`, `plugdev`, `users`, `bluetooth`, `netdev`, `lp`, `scanner`; bisa `sudo` |

- Home masing-masing akun berizin `700`; aturan sudoers berizin `440` di `/etc/sudoers.d/99-spideros-no-sudo` berisi `!ALL`.
- Spider dikeluarkan eksplisit dari grup `sudo`; boot memakai `live-config.nocomponents=sudo,policykit` supaya live-config tidak mengembalikan hak sudo/pkexec saat boot.
- Root dikunci (`passwd -l root`).
- `ufw` aktif dengan kebijakan default: tolak koneksi masuk, izinkan koneksi keluar (divalidasi `systemctl is-enabled ufw` saat build).
- Hostname: `spideros`

## Build v1.1 — perbaikan keamanan (2026-12-10)

| Item | Nilai |
|---|---|
| Nama ISO | `spideros-v1.1.iso` |
| Perubahan | `live-config.nocomponents=sudo,policykit`; spider dihapus eksplisit dari grup `sudo` + assertion `sudo -n` di hook `0060`; ufw strict (`default deny incoming`, `default allow outgoing`, assertion `systemctl is-enabled ufw`) |
| Verifikasi | `scripts/verify-users.sh` di VM test — penolakan sudo untuk `spider` sudah lolos |
| SHA-256 | belum dicatat — isi dari hasil `Get-FileHash` di bawah |

Tabel v1.0 di atas adalah rilis historis; jangan dipakai untuk memverifikasi ISO v1.1.

## Verifikasi unduhan

```powershell
Get-FileHash spideros-v1.1.iso -Algorithm SHA256
```

Hasilnya dibandingkan dengan nilai SHA-256 v1.1 di atas (atau yang dicatat di `docs/catatan.md`).

## Keterbatasan

- Secure Boot harus dimatikan saat boot dari flashdisk
- Tidak tersedia installer permanen
- Sistem live tidak menyimpan perubahan setelah reboot
- Driver NVIDIA proprietary tidak disertakan
- ISO tidak berisi komik berhak cipta; pengguna mengisi sendiri folder `/usr/share/spideros/comics/`
- Dukungan WiFi bergantung pada firmware yang tersedia untuk chipset perangkat

## Sumber

- Repo: https://github.com/SerenaaaaRN/spider-os
- Prosedur build: `scripts/build.sh`
- Panduan pengguna: `docs/panduan_pengguna.md`
- Catatan pengerjaan: `docs/catatan.md`

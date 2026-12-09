# SpiderOS

Distribusi **live Debian 13 (trixie)** bertema Spider-Man yang dibangun dengan `live-build`, memakai desktop **XFCE 4.20**, dan menyertakan **Spider-Sense** — monitor sistem berbasis Rust yang membaca dan mem-parsing `/proc` secara langsung.

SpiderOS berjalan langsung dari flashdisk tanpa instalasi ke hard disk. ISO bersifat hybrid sehingga dapat boot baik di BIOS maupun UEFI.

**Stack:** Debian 13 · live-build · Rust · XFCE 4.20 · Python (aset visual)

## Tampilan

| Plymouth saat boot                                                | Desktop + Spider-Sense                                                        |
| ----------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| ![Splash Plymouth SpiderOS](docs/screenshots/P10-boot-bios-1.png) | ![Desktop SpiderOS dengan Spider-Sense](docs/screenshots/P10-boot-bios-2.png) |

## Fitur

- **Langsung dipakai** — ISO hybrid ±1,8 GB, auto-boot ke desktop, tanpa proses instalasi.
- **Satu identitas visual** — wallpaper, greeter, Plymouth, boot loader, terminal, dan prompt memakai palet warna yang sama dengan Spider-Sense.
- **Spider-Sense** — monitor sistem Rust std-only dengan parser `/proc` manual, sampler CPU delta, renderer ANSI, status Tenang/Waspada/BAHAYA, dan 15 unit test.
- **Satu biner, dua mode** — `neofetch` menampilkan satu frame lalu kembali ke prompt; `spider-sense` atau `sense` menampilkan mode live.
- **Siap offline** — browser, pemutar media, pembaca komik CBZ/CBR dengan bookmark, dan empat game tersedia langsung dari menu.
- **Mudah dibangun ulang** — seluruh konfigurasi berupa berkas di Git, dengan cache paket yang tetap dipakai antar build.

## Status rilis

[![Build ISO](https://github.com/SerenaaaaRN/spider-os/actions/workflows/build-iso.yml/badge.svg)](https://github.com/SerenaaaaRN/spider-os/actions/workflows/build-iso.yml)

| Item   | Nilai               |
| ------ | ------------------- |
| ISO    | `spideros-v1.1.iso` |
| Ukuran | ~1,9 GB             |

## Struktur repositori

| Folder                | Isi                                                                               |
| --------------------- | --------------------------------------------------------------------------------- |
| `auto/`               | Konfigurasi `lb config` (distribusi trixie, arsitektur amd64, ISO hybrid)         |
| `config/`             | Daftar paket, hook template, dan berkas tema untuk chroot                         |
| `scripts/`            | Skrip build, staging Rust, pemasangan hook, boot loader, dan sinkronisasi artefak |
| `tools/spider-sense/` | Sumber Rust Spider-Sense beserta test dan panduan pengembangan                    |
| `docs/`               | Dokumentasi modul, catatan progres, laporan, panduan pengguna, dan catatan rilis  |
| `assets-final/`       | Aset visual final (PNG)                                                           |
| `assets-src/`         | Sumber vektor logo                                                                |
| `dist/`               | Artefak build: ISO, `.sha256`, dan proposal (di-ignore Git)                       |

Semua hook disimpan sebagai template terlacak di `config/hooks-templates/`. Folder `config/hooks/` di-ignore dan dibuat di VM oleh `scripts/install-hooks.sh`.

## Unduh ISO

Unduh ISO SpiderOS dari GitHub Actions:
https://github.com/SerenaaaaRN/spider-os/actions/workflows/build-iso.yml

1. Pilih run sukses teratas (tag `v1.1`) → bagian **Artifacts** →
   `spideros-iso-<run_number>` → unduh ZIP (±2 GB).
2. Ekstrak ZIP, lalu verifikasi di Windows:

   ```powershell
   Get-FileHash .\spideros-v1.1.iso -Algorithm SHA256
   ```

   Hasilnya harus sama dengan isi `spideros-v1.1.iso.sha256` yang satu paket dengan ISO itu.

Lewat CLI:

```bash
gh run list --workflow build-iso.yml --limit 5
gh run download <run-id> -n spideros-iso-<run-number> -D dist
```

> Artifact tersimpan **14 hari**. Kalau sudah kedaluwarsa, maintainer cukup menjalankan
> workflow lewat **Run workflow** atau push tag `ci-*`.

Lanjut ke bagian **Memakai ISO**.

## Memakai ISO

1. Buat flashdisk dari `spideros-v1.1.iso` (hasil unduhan di atas) dengan Rufus atau Balena Etcher.
2. Jika diperlukan, matikan Secure Boot di BIOS saat boot pertama.
3. Sistem masuk otomatis sebagai user `spider` dengan kata sandi `live`.
4. Jalankan monitor sistem:

```bash
neofetch                 # satu frame, prompt langsung kembali
spider-sense             # mode live, hentikan dengan Ctrl+C
spider-sense --once      # satu frame lalu keluar
spider-sense --no-color  # tanpa warna ANSI
spider-sense --version   # spider-sense 1.0.0 (Rust, std-only)
```

Komik ditempatkan sendiri oleh pengguna di `/usr/share/spideros/comics/`, lalu dibuka lewat aplikasi "SpiderOS Comics".

## Target pengguna dan akun

SpiderOS ditujukan untuk **penggemar Spider-Man / pengguna muda**: distro live yang menarik secara visual, ringan, dan langsung pakai.

| Akun     | Kata sandi | Hak                                                      |
| -------- | ---------- | -------------------------------------------------------- |
| `spider` | `live`     | User harian, auto-login, tanpa sudo                      |
| `admin`  | `admin123` | Administrator, punya sudo (grup `sudo` + grup perangkat) |

Pemisahan akun dipakai sebagai pengaman: `spider` tidak bisa menjalankan `sudo`, `admin` satu-satunya yang bisa memasang paket atau mengubah sistem. Firewall `ufw` aktif menyaring koneksi masuk.

## Dokumentasi

- [`docs/index.md`](docs/index.md) — peta seluruh dokumentasi
- [`docs/panduan_pengguna.md`](docs/panduan_pengguna.md) — panduan penggunaan ISO
- [`docs/release_notes.md`](docs/release_notes.md) — catatan rilis
- [`docs/catatan.md`](docs/catatan.md) — log pengerjaan dan hasil uji
- [`docs/desain.md`](docs/desain.md) — palet dan spesifikasi aset visual
- [`docs/modules/`](docs/modules/) — modul phase, `modul_guide.md` dihasilkan oleh `python scripts/generate-modul.py`

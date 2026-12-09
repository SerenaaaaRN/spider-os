#!/bin/bash
# Verifikasi kebijakan akun & sudo SpiderOS di dalam VM hasil boot ISO.
# Pemakaian (login sebagai admin dulu):  sudo bash scripts/verify-users.sh
set -u

F=/etc/sudoers.d/99-spideros-no-sudo
FAIL=0
ok(){ echo "[PASS] $*"; }
no(){ echo "[FAIL] $*"; FAIL=1; }

echo "=== Akun & grup ==="
id spider >/dev/null 2>&1 && ok "spider ada" || no "spider tidak ada"
id admin  >/dev/null 2>&1 && ok "admin ada"  || no "admin tidak ada"
if id -nG spider 2>/dev/null | grep -qw sudo; then no "spider MASIH di grup sudo"; else ok "spider tidak di grup sudo"; fi
if id -nG admin  2>/dev/null | grep -qw sudo; then ok "admin di grup sudo"; else no "admin tidak di grup sudo"; fi

echo "=== sudoers ==="
[ -f "$F" ] && ok "file ada" || no "file tidak ada"
if [ -f "$F" ]; then
    M=$(stat -c '%a' "$F"); O=$(stat -c '%U:%G' "$F")
    [ "$M" = 440 ]       && ok "mode 0440"       || no "mode salah: $M"
    [ "$O" = root:root ] && ok "owner root:root" || no "owner salah: $O"
    visudo -cf "$F" >/dev/null 2>&1 && ok "sintaks valid" || no "visudo gagal"
    grep -Eq '^spider[[:space:]]+ALL=\(ALL:ALL\)[[:space:]]+!ALL[[:space:]]*$' "$F" \
        && ok "rule !ALL ada" || no "rule !ALL tidak ada"
fi

echo "=== Uji privilege nyata ==="
if su -s /bin/bash - spider -c 'sudo -n true' >/dev/null 2>&1; then
    no "spider BISA sudo (-n)"
else
    ok "spider ditolak sudo (-n)"
fi
if su -s /bin/bash - spider -c "printf 'live\\n' | sudo -S -p '' true" >/dev/null 2>&1; then
    no "spider BISA sudo dengan password"
else
    ok "spider ditolak sudo dengan password"
fi
if su -s /bin/bash - admin -c "printf 'admin123\\n' | sudo -S -p '' id -u" 2>/dev/null | grep -qx 0; then
    ok "admin bisa sudo (uid=0)"
else
    no "admin GAGAL sudo"
fi

echo "=== Polkit / pkexec (H-1) ==="
if su -s /bin/bash - spider -c 'pkcheck --action-id org.freedesktop.policykit.exec --process $$' >/dev/null 2>&1; then
    no "spider ber-otoritas pkexec (pkcheck = 0)"
else
    ok "pkcheck spider ditolak (non-zero)"
fi

echo "=== Firewall (M-1) ==="
if [ "$(systemctl is-active ufw 2>/dev/null)" = active ]; then
    ok "ufw aktif"
else
    no "ufw tidak aktif: $(systemctl is-active ufw 2>/dev/null || echo unknown)"
fi
if sudo ufw status verbose 2>/dev/null | grep -q 'deny (incoming), allow (outgoing)'; then
    ok "default ufw: deny incoming, allow outgoing"
else
    no "default ufw tidak sesuai"
fi

echo "=== Tambahan ==="
for u in spider admin; do
    m=$(stat -c '%a' "/home/$u" 2>/dev/null || echo '?')
    [ "$m" = 700 ] && ok "home $u = 0700" || no "home $u = $m"
done
[ "$(passwd -S root | awk '{print $1}')" = L ] && ok "root terkunci" || no "root tidak terkunci"

[ "$FAIL" -eq 0 ] && echo "HASIL: SEMUA LULUS" || echo "HASIL: ADA YANG GAGAL"
exit "$FAIL"

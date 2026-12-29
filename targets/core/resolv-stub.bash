#!/usr/bin/env blarg

# Stub mode is the recommended resolv.conf mode per systemd-resolved(8). In uplink
# mode, programs that read resolv.conf directly (Go/Caddy) query only the first
# listed server and don't fall over on NXDOMAIN, so they never reach tailscale
# MagicDNS and can't resolve *.ts.net names.
RESOLV_CONF=/etc/resolv.conf
STUB_RESOLV_CONF=/run/systemd/resolve/stub-resolv.conf

satisfied_if() {
  test -e "${STUB_RESOLV_CONF}" \
    && test_symlink "${STUB_RESOLV_CONF}" "${RESOLV_CONF}"
}

apply() {
  test -e "${STUB_RESOLV_CONF}" \
    || panic "systemd-resolved stub missing; is systemd-resolved running?"
  as_root ln --symbolic --force --no-dereference "../run/systemd/resolve/stub-resolv.conf" "${RESOLV_CONF}"
}

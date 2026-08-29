# The console banner shows the address an admin needs to SSH in. A NetworkManager
# dispatcher hook keeps it current: it fires whenever a connection activates or a
# lease changes, so nothing races DHCP, and agetty re-reads /etc/issue on every
# prompt. agetty's own \4 escape is not usable here — it resolves to the first
# interface, which on this target is Docker's bridge (172.17.0.1).
install -d -m 755 /etc/NetworkManager/dispatcher.d
cat >/etc/NetworkManager/dispatcher.d/50-omarchy-server-issue <<'EOF'
#!/bin/bash
# Use the source address of the default route. Enumerating interfaces instead
# would advertise Docker's bridge address rather than the reachable one.
addr=$(ip -4 route get 1.1.1.1 2>/dev/null | sed -n 's/.* src \([0-9.]*\).*/\1/p')
cat >/etc/issue <<ISSUE
Omarchy Server
Host: \n
IP: ${addr:-unavailable}

ISSUE
EOF
chmod 755 /etc/NetworkManager/dispatcher.d/50-omarchy-server-issue

# Seed the banner so the first prompt is sane before any dispatcher event fires.
cat >/etc/issue <<'EOF'
Omarchy Server
Host: \n
IP: (acquiring)

EOF
chmod 644 /etc/issue

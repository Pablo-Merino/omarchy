# Server services must be enabled but not started in the installer chroot.
systemctl set-default multi-user.target
install -d -m 700 /etc/NetworkManager/system-connections
cat >/etc/NetworkManager/system-connections/omarchy-server-ethernet.nmconnection <<'EOF'
[connection]
id=Omarchy Server Ethernet
type=ethernet
autoconnect=true

[ethernet]

[ipv4]
method=auto

[ipv6]
method=auto
EOF
chmod 600 /etc/NetworkManager/system-connections/omarchy-server-ethernet.nmconnection
systemctl enable NetworkManager.service
systemctl mask systemd-networkd.service systemd-networkd.socket
systemctl enable systemd-resolved.service
systemctl enable sshd.service
systemctl enable docker.service
systemctl enable systemd-oomd.service
systemctl enable fstrim.timer
systemctl mask NetworkManager-wait-online.service

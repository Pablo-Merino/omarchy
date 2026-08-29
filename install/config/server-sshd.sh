install -d -m 755 /etc/ssh/sshd_config.d
cat >/etc/ssh/sshd_config.d/20-omarchy-server.conf <<'EOF'
PermitRootLogin no
PasswordAuthentication yes
PubkeyAuthentication yes
KbdInteractiveAuthentication no
MaxAuthTries 4
EOF
chmod 644 /etc/ssh/sshd_config.d/20-omarchy-server.conf
ssh-keygen -A
sshd -t

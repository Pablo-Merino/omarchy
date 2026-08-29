# Allow nothing in except rate-limited SSH; allow all outbound traffic.
ufw default deny incoming
ufw default allow outgoing
ufw limit 22/tcp comment 'omarchy-server-sshd'

# ufw-docker needs UFW to report active while its rules are installed in chroot.
install_ufw_docker_rules() {
  local shim_dir status ufw_docker_bin

  ufw_docker_bin=$(command -v ufw-docker)
  shim_dir=$(mktemp -d)
  cat >"$shim_dir/ufw" <<'EOF'
#!/bin/bash
[[ ${1:-} == "status" ]] && { echo "Status: active"; exit 0; }
exec /usr/bin/ufw "$@"
EOF
  sed "0,/^PATH=/s#^PATH=.*#PATH=\"$shim_dir:/bin:/usr/bin:/sbin:/usr/sbin:/snap/bin/\"#" \
    "$ufw_docker_bin" >"$shim_dir/ufw-docker"
  chmod 755 "$shim_dir/ufw" "$shim_dir/ufw-docker"
  "$shim_dir/ufw-docker" install && status=0 || status=$?
  rm -rf "$shim_dir"
  return "$status"
}

install_ufw_docker_rules
sed -i 's/^ENABLED=.*/ENABLED=yes/' /etc/ufw/ufw.conf
systemctl enable ufw.service

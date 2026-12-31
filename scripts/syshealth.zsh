(
  echo "========== SYSTEM =========="
  hostnamectl 2>/dev/null
  echo

  echo "========== OS =========="
  cat /etc/os-release 2>/dev/null
  echo

  echo "========== KERNEL =========="
  uname -a
  echo

  echo "========== CPU =========="
  lscpu
  echo

  echo "========== MEMORY =========="
  free -h
  echo
  echo "--- Detailed RAM ---"
  sudo dmidecode -t memory 2>/dev/null
  echo

  echo "========== GPU =========="
  lspci | grep -Ei 'vga|3d|display'
  echo
  command -v nvidia-smi >/dev/null && nvidia-smi
  echo

  echo "========== STORAGE =========="
  lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINT,MODEL
  echo
  df -h
  echo

  echo "========== DISK HEALTH (SMART) =========="

  disks=()

  for d in /dev/sd*; do
    [ -b "$d" ] && disks+=("$d")
  done

  for d in /dev/nvme*n1; do
    [ -b "$d" ] && disks+=("$d")
  done

  for d in "${disks[@]}"; do
    echo "### $d ###"
    sudo smartctl -H -A "$d"
    echo
  done

  echo "========== TEMPERATURES =========="
  command -v sensors >/dev/null && sensors
  echo

  echo "========== BATTERY =========="
  BAT=$(upower -e 2>/dev/null | grep battery | head -n1)

  if [ -n "$BAT" ]; then
    upower -i "$BAT"
  else
    echo "No battery detected"
  fi
  echo

  echo "========== NETWORK =========="
  ip addr
  echo
  echo "--- Routing ---"
  ip route
  echo
  echo "--- Listening Ports ---"
  ss -tulpn
  echo

  echo "========== USB =========="
  lsusb
  echo

  echo "========== PCI =========="
  lspci
  echo

  echo "========== AUDIO =========="
  pactl info 2>/dev/null
  echo
  pactl list short sinks 2>/dev/null
  echo

  echo "========== SYSTEMD FAILED SERVICES =========="
  systemctl --failed
  echo

  echo "========== JOURNAL ERRORS (current boot) =========="
  journalctl -p 3 -xb --no-pager
  echo

  echo "========== TOP MEMORY PROCESSES =========="
  ps aux --sort=-%mem | head
  echo

  echo "========== TOP CPU PROCESSES =========="
  ps aux --sort=-%cpu | head
  echo

  echo "========== UPTIME =========="
  uptime
  echo

  echo "========== LOAD =========="
  cat /proc/loadavg
  echo

  echo "========== FILESYSTEM / KERNEL WARNINGS =========="
  dmesg --level=err,warn 2>/dev/null | tail -100
  echo

  echo "========== BIOS =========="
  sudo dmidecode -t bios 2>/dev/null
  echo

  echo "========== INSTALLED KERNEL MODULES =========="
  lsmod | head -50
  echo

  # echo "========== PACMAN HEALTH =========="
  # command -v pacman >/dev/null && pacman -Qkk 2>/dev/null | grep -v ', 0 altered files'
  # echo

  echo "========== SECURITY =========="
  command -v ufw >/dev/null && sudo ufw status verbose
  echo
  command -v fail2ban-client >/dev/null && sudo fail2ban-client status
  echo

  echo "========== DONE =========="
) | tee ~/system_health_$(date +%F_%H-%M-%S).log

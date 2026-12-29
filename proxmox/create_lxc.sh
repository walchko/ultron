#!/bin/bash
# FIXME: Can I make this generic for debian and devuan?
# The awk command keeps messing up on variables

set -e

# ANSI Color Definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

banner() {
  local msg="$1"
  local color="${2:-$CYAN}"        # Defaults to Cyan
  local char="${3:-/}"             # Defaults to '/'
  local len=$(( ${#msg} + 8 ))     # Calculate width using plain text ONLY
  local line

  printf -v line '%*s' "$len" ''
  line="${line// /$char}"

  echo -e "${color}${line}${RESET}"
  echo -e "${color}${char}${char}${char}${RESET} ${BOLD}${msg}${RESET} ${color}${char}${char}${char}${RESET}"
  echo -e "${color}${line}${RESET}"
}

CTID=$(pvesh get /cluster/nextid)

read -rsp ">> Enter LXC distro (debian or devuan): " LXC_DISTRO
if [ "$LXC_DISTRO" != "devuan" ] && [ "$LXC_DISTRO" != "debian" ]; then
  echo -e "${RED}*** Invalid distro: $LXC_DISTRO ***${RESET}"
  exit 1
fi
read -rsp ">> Enter LXC host name (ex, cool_lxc): " LXC_NAME
read -rsp ">> Enter memory in kB (ex, 1024): " LXC_MEMORY
read -rsp ">> Enter file system size in GB (ex, 8): " LXC_FS
while true; do
  read -rsp "$(echo -e "${YELLOW}>> Enter root password for LXC $CTID:${RESET} ")" LXC_PASS; echo
  read -rsp "$(echo -e "${YELLOW}>> Confirm root password:${RESET} ")" LXC_PASS_CONFIRM; echo
  [ "$LXC_PASS" = "$LXC_PASS_CONFIRM" ] && [ -n "$LXC_PASS" ] && break
  echo -e "${RED}*** Passwords do not match or are empty. Try again. ***${RESET}"
done
unset LXC_PASS_CONFIRM

pveam update
# TEMPLATE=$(pveam available --section system | awk '/debian-.*-standard/ {print $2}' | sort -V | tail -n 1)
# DISTRO="debian"   # Or "devuan"
TEMPLATE=$(pveam available --section system | awk -v d="$LXC_DISTRO" '$2 ~ "^"d"-.*-standard_.*_amd64\\.tar\\." {print $2}' | sort -V | tail -n 1)
pveam download local "$TEMPLATE"

pct create "$CTID" "local:vztmpl/$TEMPLATE" \
  --hostname "$LXC_NAME" \
  --cores 1 \
  --memory "$LXC_MEMORY" \
  --swap "$LXC_MEMORY" \
  --rootfs local-lvm:"$LXC_FS" \
  --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --unprivileged 1 \
  --features nesting=1 \
  --password "$LXC_PASS" \
  --ssh-public-keys ~/.ssh/id_ed25519.pub \
  --start 1

unset LXC_PASS

banner "Container $CTID ($TEMPLATE) is live!" "$GREEN" "/"

#!/bin/bash
# FIXME: create_devuan_lxc.sh <host_name> <ram_size> <fs_size>
# have smart defaults for missing values
# ram=1G
# fs=8G
# name=always required

# FIXME: devuan-5.0-standard_[[xxx]]_amd64.tar.zst
# what should xxx be?

pct create 200 local:vztmpl/devuan-5.0-standard_xxx_amd64.tar.zst \
  --hostname devuan-ct \
  --memory 512 --cores 1 \
  --rootfs local-lvm:8 \
  --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --ostype devuan \
  --unprivileged 1 \
  --start 1

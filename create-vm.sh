#!/usr/bin/env bash
set -euo pipefail

# Default configuration values
VM_NAME="main"
MEMORY="8192"
VCPUS="4"
OS_VARIANT="ubuntu24.04"
DISK_SIZE="20"
BACKING_STORE="/var/lib/libvirt/images/noble-server-cloudimg-amd64.img"
CLOUD_INIT="main-cloudinit.yaml"
BRIDGE="br0"
DISK_PATH=""

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Options:
  -n, --name NAME             VM name (default: ${VM_NAME})
  -m, --memory MB             Memory size in MB (default: ${MEMORY})
  -c, --vcpus COUNT           Number of vCPUs (default: ${VCPUS})
  -v, --os-variant VARIANT    OS variant (default: ${OS_VARIANT})
  -s, --size GB               Disk size in GB (default: ${DISK_SIZE})
  -p, --disk-path PATH        Custom target disk path (default: /var/lib/libvirt/images/<NAME>.qcow2)
  -b, --backing-store PATH    Base cloud image path (default: ${BACKING_STORE})
  -u, --cloud-init PATH       Cloud-init user-data file (default: ${CLOUD_INIT})
  -N, --network BRIDGE        Network bridge interface (default: ${BRIDGE})
  -h, --help                  Display this help message and exit
EOF
  exit 0
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -n|--name)
      VM_NAME="$2"
      shift 2
      ;;
    -m|--memory)
      MEMORY="$2"
      shift 2
      ;;
    -c|--vcpus)
      VCPUS="$2"
      shift 2
      ;;
    -v|--os-variant)
      OS_VARIANT="$2"
      shift 2
      ;;
    -s|--size)
      DISK_SIZE="$2"
      shift 2
      ;;
    -p|--disk-path)
      DISK_PATH="$2"
      shift 2
      ;;
    -b|--backing-store)
      BACKING_STORE="$2"
      shift 2
      ;;
    -u|--cloud-init)
      CLOUD_INIT="$2"
      shift 2
      ;;
    -N|--network)
      BRIDGE="$2"
      shift 2
      ;;
    -h|--help)
      usage
      ;;
    *)
      echo "Error: Unknown option '$1'" >&2
      usage
      ;;
  esac
done

# Resolve default disk path if not explicitly provided
if [[ -z "${DISK_PATH}" ]]; then
  DISK_PATH="/var/lib/libvirt/images/${VM_NAME}.qcow2"
fi

# Validate cloud-init file existence
if [[ ! -f "${CLOUD_INIT}" ]]; then
  echo "Error: Cloud-init file '${CLOUD_INIT}' does not exist." >&2
  exit 1
fi

echo "Creating VM '${VM_NAME}' with ${MEMORY}MB RAM, ${VCPUS} vCPUs on bridge '${BRIDGE}'..."

sudo virt-install \
  --name "${VM_NAME}" \
  --memory "${MEMORY}" \
  --vcpus "${VCPUS}" \
  --os-variant "${OS_VARIANT}" \
  --disk "path=${DISK_PATH},size=${DISK_SIZE},backing_store=${BACKING_STORE},bus=virtio" \
  --cloud-init "user-data=${CLOUD_INIT}" \
  --network "bridge=${BRIDGE},model=virtio" \
  --graphics none \
  --import \
  --noautoconsole

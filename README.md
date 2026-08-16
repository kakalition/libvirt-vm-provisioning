# KVM / libvirt Cloud-Init VM Provisioning

Automated provisioning script to deploy cloud-init enabled KVM virtual machines backed by QEMU copy-on-write storage overlays and bridged networking.

---

## Directory Structure

```text
.
├── create-vm.sh                 # VM provisioning script with CLI flags
├── main-cloudinit.yaml          # Cloud-init configuration (user, SSH, packages, network)
├── noble-server-cloudimg-amd64.img # Default base cloud image (backing store)
└── README.md                    # Documentation
```

---

## Prerequisites

Ensure the required virtualization packages, bridge network, and permissions are configured on the host:

```bash
sudo apt update
sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-clients virtinst bridge-utils
```

* **Network Bridge:** A functioning network bridge (default: `br0`) configured on the host.
* **Base Cloud Image:** Place your target cloud image (e.g., Ubuntu, Debian, CentOS, AlmaLinux) in `/var/lib/libvirt/images/` or supply a custom path via `-b`.

---

## Cloud-Init Configuration (`main-cloudinit.yaml`)

The included `main-cloudinit.yaml` handles guest initial setup:

* **Default User:** `ubuntu` with authorized SSH public key authentication (password authentication disabled).
* **Hostname:** `main-box` (configurable per deployment).
* **Networking:** Netplan v2 configuring `enp1s0` to obtain an IP address via DHCP.
* **Packages & Services:** Automatically installs and enables `qemu-guest-agent` and `curl`.

---

## Usage

Make the script executable:

```bash
chmod +x create-vm.sh
```

### 1. Deploy with Defaults

Provisions a VM named `ci-cd-infra` with 8 GB RAM, 4 vCPUs, 20 GB overlay disk, and bridged to `br0`:

```bash
./create-vm.sh
```

### 2. Deploy with Custom Arguments

```bash
./create-vm.sh \
  --name worker-node-01 \
  --memory 4096 \
  --vcpus 2 \
  --size 40 \
  --os-variant debian12 \
  --backing-store /var/lib/libvirt/images/debian-12-generic-amd64.qcow2 \
  --cloud-init ./main-cloudinit.yaml \
  --network br0
```

### Available Options

| Option | Flag | Default Value | Description |
| --- | --- | --- | --- |
| **VM Name** | `-n`, `--name` | `ci-cd-infra` | Domain name for the virtual machine |
| **Memory** | `-m`, `--memory` | `8192` | Allocated RAM in MB |
| **vCPUs** | `-c`, `--vcpus` | `4` | Number of virtual CPU cores |
| **OS Variant** | `-v`, `--os-variant` | `ubuntu24.04` | OS optimization profile for `virt-install` |
| **Disk Size** | `-s`, `--size` | `20` | Dynamic disk overlay size in GB |
| **Disk Path** | `-p`, `--disk-path` | `/var/lib/libvirt/images/<NAME>.qcow2` | Custom path for the resulting QCOW2 overlay |
| **Backing Store** | `-b`, `--backing-store` | `/var/lib/libvirt/images/noble-server-cloudimg-amd64.img` | Base qcow2/raw/img cloud image |
| **Cloud-Init** | `-u`, `--cloud-init` | `main-cloudinit.yaml` | Path to the cloud-init YAML file |
| **Network Bridge** | `-N`, `--network` | `br0` | Host bridge interface |
| **Help** | `-h`, `--help` | — | Display help menu and exit |

---

## Post-Provisioning Management

### Find the VM IP Address

Using `qemu-guest-agent` or `virsh`:

```bash
virsh domifaddr <VM_NAME> --source agent
```

### Connect via SSH

```bash
ssh <USER>@<VM_IP>
```

### Lifecycle Commands

```bash
# View running VMs
virsh list

# Shutdown gracefully
virsh shutdown <VM_NAME>

# Start VM
virsh start <VM_NAME>

# Destroy and delete storage
virsh destroy <VM_NAME>
virsh undefine <VM_NAME> --remove-all-storage
```

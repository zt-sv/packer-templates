source "vmware-iso" "golden-image" {
  version                = var.vmware_virtual_hardware_version
  guest_os_type          = var.vmware_guest_os_type
  cores                  = var.cores
  network                = "nat"
  network_adapter_type   = "VMXNET3"
  disk_adapter_type      = "pvscsi"
}

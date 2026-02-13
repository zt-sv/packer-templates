source "virtualbox-iso" "golden-image" {
  guest_os_type          = var.vbox_guest_os_type
  hard_drive_interface   = "virtio"
  nic_type               = "virtio"
  gfx_vram_size          = 16
  gfx_controller         = "vboxsvga"
  iso_interface          = "sata"
  vboxmanage             = [
    # https://github.com/hashicorp/packer/issues/12118#issuecomment-1338476690
    ["modifyvm", "{{.Name}}", "--nat-localhostreachable1", "on"],
  ]
}

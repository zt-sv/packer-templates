data "git-commit" "cwd-head" {}

locals {
  truncated_sha = substr(data.git-commit.cwd-head.hash, 0, 8)
  build_date    = formatdate("YYYY-MM-DD", timestamp())
  vm_name       = "Rocky${var.rocky_version}-${local.build_date}-${local.truncated_sha}"
  iso_url       = "${var.rocky_repository_url}/${var.rocky_version}/isos/x86_64/Rocky-${var.rocky_version}-x86_64-minimal.iso"
  iso_checksum  = "file:${local.iso_url}.CHECKSUM"
  export_path   = "${abspath(path.cwd)}/artifacts/${local.vm_name}"
  repo_list     = [
    {
      name : "BaseOS",
      url : "${var.rocky_repository_url}/${var.rocky_version}/BaseOS/x86_64/os/",
    },
    {
      name : "AppStream",
      url : "${var.rocky_repository_url}/${var.rocky_version}/AppStream/x86_64/os/",
    },
    {
      name : "extras",
      url : "${var.rocky_repository_url}/${var.rocky_version}/extras/x86_64/os/",
    },
    {
      name : "devel",
      url : "${var.rocky_repository_url}/${var.rocky_version}/devel/x86_64/os/",
    },
  ]
  kickstart = templatefile("${abspath(path.root)}/templates/kickstart.pkrtpl", {
    build_username : var.provisioner_username,
    build_password : var.provisioner_password,
    lvm_layout : var.lvm_layout,
    repo_list : local.repo_list,
    guest_timezone : var.guest_timezone,
    install_packages : var.install_packages,
    uninstall_packages : var.uninstall_packages,
  })
}

source "vmware-iso" "golden-image" {
  vm_name       = local.vm_name
  version       = var.vmware_virtual_hardware_version
  guest_os_type = var.vmware_guest_os_type

  headless = true

  # Hardware configuration
  cpus                 = var.cpus
  cores                = var.cores
  memory               = var.memory
  disk_size            = var.disk_size
  network              = "nat"
  network_adapter_type = "VMXNET3"

  disk_adapter_type = "pvscsi"

  # ISO Configuration
  iso_url      = local.iso_url
  iso_checksum = local.iso_checksum

  # Http directory configuration
  http_content = {
    "/kickstart.ks" = local.kickstart,
  }

  # Communicator configuration
  communicator           = "ssh"
  ssh_username           = var.provisioner_username
  ssh_password           = var.provisioner_password
  ssh_timeout            = "60m"
  ssh_handshake_attempts = 10

  # Boot Configuration
  boot_wait    = "5s"
  boot_command = [
    "<up><tab> inst.text inst.ks=http://{{ .HTTPIP }}:{{ .HTTPPort }}/kickstart.ks<enter><wait><enter>",
  ]
  shutdown_command = "sudo /sbin/halt -h -p"

  # Export configuration
  format           = "ova"
  output_directory = "${local.export_path}/vmware"
}
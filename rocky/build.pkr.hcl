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
  boot_command = [
    "<up><tab> inst.text inst.ks=http://{{ .HTTPIP }}:{{ .HTTPPort }}/kickstart.ks<enter><wait><enter>",
  ]
  sources_list = [
    "sources.vmware-iso.golden-image",
    "sources.virtualbox-iso.golden-image",
  ]
}

build {
  name    = "golden-image"
  sources = local.sources_list

  dynamic "source" {
    for_each = local.sources_list
    labels   = [source.value]

    content {
      vm_name      = local.vm_name
      headless     = true
      cpus         = var.cpus
      memory       = var.memory
      disk_size    = var.disk_size
      iso_url      = local.iso_url
      iso_checksum = local.iso_checksum
      http_content = {
        "/kickstart.ks" = local.kickstart,
      }
      communicator           = "ssh"
      ssh_username           = var.provisioner_username
      ssh_password           = var.provisioner_password
      ssh_timeout            = "60m"
      ssh_handshake_attempts = 10
      boot_wait              = "5s"
      boot_command           = local.boot_command
      shutdown_command       = "sudo /sbin/halt -h -p"
      format                 = "ova"
      output_directory       = "${local.export_path}/${source.value}"
    }
  }

  provisioner "ansible" {
    playbook_file    = "${abspath(path.cwd)}/ansible/playbook.yaml"
    galaxy_file      = "${abspath(path.cwd)}/ansible/requirements.yaml"
    roles_path       = "${abspath(path.cwd)}/ansible/roles"
    collections_path = "${abspath(path.cwd)}/ansible/collections"
    sftp_command     = "/usr/libexec/openssh/sftp-server -e"
    ansible_env_vars = [
      "ANSIBLE_CONFIG=${abspath(path.cwd)}/ansible/ansible.cfg",
    ]
    extra_arguments = [
      "--scp-extra-args",
      "'-O'",
    ]
  }

  post-processor "vagrant" {
    only                 = ["virtualbox-iso.golden-image"]
    compression_level    = 6
    keep_input_artifact  = true
    output               = "${local.export_path}/vagrant-box/${local.vm_name}.box"
    vagrantfile_template = "${abspath(path.root)}/templates/vagrant.pkrtpl"
  }
}

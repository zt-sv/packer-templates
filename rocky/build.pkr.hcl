build {
  name    = "golden-image"
  sources = [
    "sources.vmware-iso.golden-image",
  ]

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
}

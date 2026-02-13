variable "rocky_version" {
  type    = string
  default = "9.7"
}

variable "rocky_repository_url" {
  description = "Repo list"
  type        = string
  default     = "https://dl.rockylinux.org/pub/rocky"
}

# See https://knowledge.broadcom.com/external/article?articleNumber=315655
variable "vmware_virtual_hardware_version" {
  description = "The virtual machine hardware version"
  type        = number
  default     = 21
}

# See https://knowledge.broadcom.com/external/article?articleNumber=321876
variable "vmware_guest_os_type" {
  description = "The guest operating system identifier for the virtual machine"
  type        = string
  default     = "rhel9_64Guest"
}

# Run 'VBoxManage list ostypes' to view all available values
variable "vbox_guest_os_type" {
  description = "The guest operating system identifier for the virtual machine"
  type        = string
  default     = "RedHat9_64"
}

# Hardware configuration
variable "cpus" {
  description = "The number of virtual CPUs cores for the virtual machine"
  type        = number
  default     = 1
}

variable "cores" {
  description = "The number of virtual CPU cores per socket for the virtual machine"
  type        = number
  default     = 1
}

variable "memory" {
  description = "The amount of memory to use for building the VM in megabytes"
  type        = number
  default     = 2048
}

variable "disk_size" {
  description = "The size, in megabytes, of the hard disk to create for the VM"
  type        = number
  default     = 20480
}

variable "provisioner_username" {
  description = "Setup provisioner username"
  type        = string
  sensitive   = true
  default     = "packer"
}

variable "provisioner_password" {
  description = "Setup provisioner password"
  type        = string
  sensitive   = true
}

# Template configuration
variable "lvm_layout" {
  description = "Root disk LVM layout"
  type        = list(object({
    mountpoint = string
    name       = string
    size       = number
    fstype     = string
    grow       = bool
    fsoptions  = list(string)
  }))

  default = [
    {
      mountpoint : "/",
      name : "root",
      size : "5120",
      fstype : "xfs",
      grow : false,
      fsoptions : [],
    },

    {
      mountpoint : "swap",
      name : "swap",
      size : "1024",
      fstype : "swap",
      grow : false,
      fsoptions : [],
    },

    # CCE-83468-9 - Ensure /home Located On Separate Partition
    {
      mountpoint : "/home",
      name : "home",
      size : "1024",
      fstype : "xfs",
      grow : true,
      fsoptions : [
        # CCE-83871-4 - Add nodev Option to /home
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_home_nodev
        "nodev",
        # CCE-83894-6 - Add nosuid Option to /home
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_home_nosuid
        "nosuid",
      ],
    },

    # CCE-90845-9 - Ensure /tmp Located On Separate Partition
    # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_partition_for_tmp
    {
      mountpoint : "/tmp",
      name : "tmp",
      size : "2048",
      fstype : "xfs",
      grow : false,
      fsoptions : [
        # CCE-83869-8 - Add nodev Option to /tmp
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_tmp_nodev
        "nodev",
        # CCE-83872-2 - Add nosuid Option to /tmp
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_tmp_nosuid
        "nosuid",
        # CCE-83885-4 - Add noexec Option to /tmp
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_tmp_noexec
        "noexec",
      ],
    },

    # CCE-83466-3 - Ensure /var Located On Separate Partition
    # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_partition_for_var
    {
      mountpoint : "/var",
      name : "var",
      size : "2048",
      fstype : "xfs",
      grow : false,
      fsoptions : [
        # CCE-83868-0 - Add nodev Option to /var
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_var_nodev
        "nodev",
        # CCE-83865-6 - Add noexec Option to /var
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_var_noexec
        "noexec",
        # CCE-83867-2 - Add nosuid Option to /var
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_var_nosuid
        "nosuid"
      ],
    },

    # CCE-90848-3 - Ensure /var/log Located On Separate Partition
    # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_partition_for_var_log
    {
      mountpoint : "/var/log",
      name : "log",
      size : "4096",
      fstype : "xfs",
      grow : false,
      fsoptions : [
        # CCE-83886-2 - Add nodev Option to /var/log
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_var_log_nodev
        "nodev",
        #  CCE-83887-0 - Add noexec Option to /var/log
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_var_log_noexec
        "noexec",
        # CCE-83870-6 - Add nosuid Option to /var/log
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_var_log_nosuid
        "nosuid",
      ],
    },

    # CCE-90847-5 - Ensure /var/log/audit Located On Separate Partition
    # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_partition_for_var_log_audit
    {
      mountpoint : "/var/log/audit",
      name : "audit",
      size : "1024",
      fstype : "xfs",
      grow : false,
      fsoptions : [
        # CCE-83882-1 - Add nodev Option to /var/log/audit
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_var_log_audit_nodev
        "nodev",
        # CCE-83878-9 - Add noexec Option to /var/log/audit
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_var_log_audit_noexec
        "noexec",
        # CCE-83893-8 - Add nosuid Option to /var/log/audit
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_var_log_audit_nosuid
        "nosuid",
      ],
    },

    # CCE-83487-9 - Ensure /var/tmp Located On Separate Partition
    # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_partition_for_var_tmp
    {
      mountpoint : "/var/tmp",
      name : "vartmp",
      size : "2048",
      fstype : "xfs",
      grow : false,
      fsoptions : [
        # CCE-83864-9 - Add nodev Option to /var/tmp
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_var_tmp_nodev
        "nodev",
        # CCE-83866-4 - Add noexec Option to /var/tmp
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_var_tmp_noexec
        "noexec",
        # CCE-83863-1 - Add nosuid Option to /var/tmp
        # Ref: https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_mount_option_var_tmp_nosuid
        "nosuid",
      ],
    },
  ]
}

variable "install_packages" {
  type        = list(string)
  description = "Packages list ensure to be installed"
  default     = [
    "bash-completion",
    "tar",
    "vim",
    "htop",

    # VMware tools and dependencies
    "open-vm-tools",
    "perl",

    # CCE-90843-4 Install AIDE https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_aide_installed
    "aide",
    # CCE-83523-1 Install sudo Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_sudo_installed
    "sudo",
    # CCE-83649-4 Ensure the audit Subsystem is Installed https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_audit_installed
    "audit",
    # CCE-84063-7 Ensure rsyslog is Installed https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_rsyslog_installed
    "rsyslog",
    # CCE-84021-5 Install firewalld Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_firewalld_installed
    "firewalld",
    # CCE-84069-4 Install libselinux Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_libselinux_installed
    "libselinux",
  ]
}

variable "uninstall_packages" {
  type        = list(string)
  description = "Packages list ensure to be uninstalled"
  default     = [
    # unnecessary firmware
    "aic94xx-firmware",
    "atmel-firmware",
    "b43-openfwwf",
    "bfa-firmware",
    "ipw2100-firmware",
    "ipw2200-firmware",
    "ivtv-firmware",
    "iwl*-firmware",
    "libertas-usb8388-firmware",
    "ql*-firmware",
    "rt61pci-firmware",
    "rt73usb-firmware",
    "xorg-x11-drv-ati-firmware",
    "zd1211-firmware",
    "cockpit",
    "alsa-*",
    "fprintd-pam",
    "intltool",
    "microcode_ctl",

    # CCE-84072-8 Uninstall mcstrans Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_mcstrans_removed
    "mcstrans",
    # CCE-84073-6 Uninstall setroubleshoot Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_setroubleshoot_removed
    "setroubleshoot",
    # CCE-84159-3 Uninstall vsftpd Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_vsftpd_removed
    "vsftpd",
    # CCE-85974-4 Uninstall httpd Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_httpd_removed
    "httpd",
    # CCE-85977-7 Uninstall dovecot Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_dovecot_removed
    "dovecot",
    # CCE-90831-9 Ensure LDAP client is not installed https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_openldap-clients_removed
    "openldap-clients",
    # CCE-84155-1 Uninstall xinetd Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_xinetd_removed
    "xinetd",
    # CCE-84151-0 Remove NIS Client https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_ypbind_removed
    "ypbind",
    # CCE-84152-8 Uninstall ypserv Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_ypserv_removed
    "ypserv",
    # CCE-84142-9 Uninstall rsh Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_rsh_removed
    "rsh",
    # CCE-84157-7 Uninstall talk Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_talk_removed
    "talk",
    # CCE-84149-4 Uninstall telnet-server Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_telnet-server_removed
    "telnet-server",
    # CCE-84146-0 Remove telnet Clients https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_telnet_removed
    "telnet",
    # CCE-84154-4 Uninstall tftp-server Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_tftp-server_removed
    "tftp-server",
    # CCE-84153-6 Remove tftp Daemon https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_tftp_removed
    "tftp",
    # CCE-84238-5 Uninstall squid Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_squid_removed
    "squid",
    # CCE-85981-9 Uninstall net-snmp Package https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_net-snmp_removed
    "net-snmp",
    # CCE-84104-9 Remove the X Windows Package Group https://static.open-scap.org/ssg-guides/ssg-rhel9-guide-cis.html#xccdf_org.ssgproject.content_rule_package_xorg-x11-server-common_removed
    "xorg-x11-server-common",
  ]
}

variable "guest_timezone" {
  type    = string
  default = "UTC"
}
packer {
  required_version = ">= 1.14.0, < 2.0.0"
  required_plugins {
    vmware = {
      version = "= 1.2.0"
      source  = "github.com/hashicorp/vmware"
    }
    ansible = {
      version = "= 1.1.4"
      source  = "github.com/hashicorp/ansible"
    }
    git = {
      version = "= 0.6.5"
      source  = "github.com/ethanmdavidson/git"
    }
    vagrant = {
      version = "= 1.1.6"
      source = "github.com/hashicorp/vagrant"
    }
    virtualbox = {
      version = "= 1.1.3"
      source = "github.com/hashicorp/virtualbox"
    }
  }
}
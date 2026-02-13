Packer templates
---

# Overview

These repository contains Packer templates may be used to build hardened Rocky VM images for VMWare.
Tested with Rocky 8 and Rocky 9.

# Prerequisites

## Dependencies

* [Hashicorp Packer](https://www.packer.io/downloads);
* One of [VMWare desktop hypervisors](https://www.vmware.com/products/desktop-hypervisor/workstation-and-fusion);
* [VMware OVFTool](https://customerconnect.vmware.com/downloads/get-download?downloadGroup=OVFTOOL441);
* [VirtualBox](https://www.virtualbox.org/manual/topics/installation.html#installation);
* [Hashicorp Vagrant](https://developer.hashicorp.com/vagrant/install);
* [Python](https://www.python.org/downloads/).

## Packer Plugins

* [Packer VMware ISO Builder](https://developer.hashicorp.com/packer/integrations/vmware/vmware/v1.2.0/);
* [Packer Ansible Provisioner](https://developer.hashicorp.com/packer/integrations/hashicorp/ansible/v1.1.4/).
* [Git Commit Data Source](https://developer.hashicorp.com/packer/integrations/ethanmdavidson/git/v0.6.5/);
* [VirtualBox](https://developer.hashicorp.com/packer/integrations/hashicorp/virtualbox/v1.1.3/);
* [Vagrant](https://developer.hashicorp.com/packer/integrations/hashicorp/vagrant/v1.1.6/).

## Python dependencies

### Create and activate Python virtual environment

```shell
python3 -m venv $(pwd)/venv
source $(pwd)/venv/bin/activate
```

### Install dependencies

```shell script
pip3 install -r requirements.txt
```

# Build image from template

## Init Packer modules for Rocky

```shell
packer init rocky
```

## Build Rocky image with Packer

```shell
packer build \
  -var "provisioner_password=%very_secret_password%" \
  rocky
```

## Build specific version

```shell
packer build \
  -var "provisioner_password=%very_secret_password%" \
  -var "rocky_version=8.10" \
  -var "vmware_guest_os_type=rhel8_64Guest" \
  rocky
```

## Build specific source

```shell
packer build \
  -only "golden-image.virtualbox-iso.golden-image" \
  rocky
```

Packer templates
---

# Overview

These repository contains Packer templates may be used to build hardened Rocky VM images for VMWare.
Tested with Rocky 8 and Rocky 9.

# Prerequisites

## Dependencies

* [Hashicorp Packer](https://www.packer.io/downloads);
* One of VMWare desktop hypervisors:
  [VMware Fusion](https://www.vmware.com/products/fusion/overview.html) for OS X;
  [VMware Workstation](https://www.vmware.com/products/workstation/overview.html) for Linux and Windows;
  or [VMware Player](https://www.vmware.com/products/player/) for Linux;
* [VMware OVFTool](https://customerconnect.vmware.com/downloads/get-download?downloadGroup=OVFTOOL441);
* [Python](https://www.python.org/downloads/).

## Packer Plugins

* [Packer VMware ISO Builder](https://developer.hashicorp.com/packer/integrations/vmware/vmware/v1.2.0/components/builder/iso);
* [Packer Ansible Provisioner](https://developer.hashicorp.com/packer/integrations/hashicorp/ansible/v1.1.4/components/provisioner/ansible).
* [Git Commit Data Source](https://developer.hashicorp.com/packer/integrations/ethanmdavidson/git/latest/components/data-source/commit).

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

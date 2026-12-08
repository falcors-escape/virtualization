#!/bin/bash

OS_VARIANT="rhel9.8"
ISO_PATH="/var/lib/libvirt/images/isos/rhel-9.8-x86_64-dvd.iso"

image_provisioner(){
virt-install \
	--connect qemu:///system \
	--name test-vm \
	--ram 3072 \
	--vcpus 2 \
	--disk size=10,format=qcow2 \
	--os-variant "$OS_VARIANT" \
	--location "$ISO_PATH" \
	--graphics none \
	--extra-args "inst.text console=ttyS0,115200n8"
}

image_provisioner

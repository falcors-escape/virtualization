#!/usr/bin/env bash
# RHEL 9.8 VM preparation. Run the commands below one section at a time.

# 1. Inspect the disk, logical volumes, and filesystem signatures.
lsblk -f
sudo pvs -o pv_name,vg_name /dev/sda8
sudo lvs -o vg_name,lv_name,lv_path,lv_size,devices vg_kvm
sudo wipefs --no-act /dev/mapper/vg_kvm-lv_isos

# 2. Create XFS only after confirming lv_isos is unused. This erases data.
sudo mkfs.xfs /dev/mapper/vg_kvm-lv_isos

# 3. Mount the LV. Confirm findmnt shows vg_kvm-lv_isos and XFS.
sudo mkdir -p /var/lib/libvirt/images/isos
sudo mount -t xfs /dev/mapper/vg_kvm-lv_isos /var/lib/libvirt/images/isos
findmnt --mountpoint /var/lib/libvirt/images/isos -o SOURCE,TARGET,FSTYPE
df -h /var/lib/libvirt/images/isos

# 4. With the LV mounted and at least 15 GiB free, copy the ISO and check access.
sudo cp /home/developer/rhel-9.8-x86_64-dvd.iso /var/lib/libvirt/images/isos/
sudo restorecon -v /var/lib/libvirt/images/isos/rhel-9.8-x86_64-dvd.iso
ls -ldZ /var/lib/libvirt/images/isos
ls -lZ /var/lib/libvirt/images/isos/rhel-9.8-x86_64-dvd.iso

# 5. Make the mount persistent. Replace <UUID> with the value from blkid.
sudo blkid -s UUID -o value /dev/mapper/vg_kvm-lv_isos
sudoedit /etc/fstab
#Add to /etc/fstab: 
UUID=<UUID> /var/lib/libvirt/images/isos xfs defaults 0 0
sudo findmnt --verify --verbose
sudo systemctl daemon-reload

# 6. From the repo directory, start test-vm and open the RHEL text installer.
osinfo-query os short-id=rhel9.8
bash -n vm_provision.sh
./vm_provision.sh

# Detach with Ctrl+]. Reconnect from the host with:
# virsh -c qemu:///system console test-vm
# Once tested run the vm_deprovisioner.sh script to destroy the vm and storage

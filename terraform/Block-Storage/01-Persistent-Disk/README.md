
# Exercise 01 — Persistent Disk

## Architecture
- Debian 12 VM: block-storage-app, e2-micro.
- Dedicated VPC and subnet; SSH through IAP without a public IP.
- Boot disk: 10 GB, pd-balanced.
- Data disk: 20 GB, pd-balanced, attached while the VM was running.
- Stable device path: /dev/disk/by-id/google-app-data.
- Filesystem: ext4, mounted at /mnt/app-data.

## Verified
- Before attachment, the VM showed only its boot disk.
- After attachment, a blank 20 GB disk appeared.
- Formatted and mounted the data disk successfully.
- Created and read /mnt/app-data/proof.txt.
- Added a UUID-based entry to /etc/fstab.
- Validated fstab without errors or warnings.
- Unmounted and mounted using only the mount path.
- Rebooted the VM: automatic mounting and file contents verified.

## Key commands
- lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
- sudo blkid /dev/disk/by-id/google-app-data
- findmnt /mnt/app-data
- df -h /mnt/app-data
- sudo findmnt --verify --verbose
- ./scripts/wait-after-reboot.sh

## Lessons learned
- Attaching a disk does not format or mount it.
- Terraform manages disk creation and attachment; filesystem setup
  and mounting were performed inside the guest OS.
- Device names such as /dev/sdb can change; use stable identifiers.
- fstab provides automatic mounting after reboot.
- nofail allows boot to continue if the data disk is unavailable;
  applications must still verify that their data mount exists.
- Reboot persistence is not a substitute for backups.
- A separate google_compute_attached_disk resource requires
  ignore_changes = [attached_disk] on the VM resource.

## Troubleshooting
- No blocking errors occurred.
- The optional IAP NumPy performance warning did not prevent SSH.

## Infrastructure status
- Infrastructure is still running for the continuing scenario.
- Cleanup has not yet been performed.

## Session closure
- Terraform-managed lab infrastructure was destroyed.
- Next session: recreate the infrastructure and restore the ext4
  filesystem, mount configuration and sample data before Exercise 02.
- Workflow: destroy lab resources at the end of every session.

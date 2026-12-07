
---

# Exercise 7 - Applied KMS / CMEK

## What We Built

- Cloud KMS Key Ring
- Symmetric CMEK key for Compute Engine disks
- Compute Engine Service Agent IAM binding
- CMEK-encrypted Persistent Disk
- VM with the CMEK disk attached
- Manual key rotation
- Second disk created after rotation

## CMEK Architecture

Cloud KMS CryptoKey
        |
        | roles/cloudkms.cryptoKeyEncrypterDecrypter
        v
Compute Engine Service Agent
        |
        v
Persistent Disk

The application VM does not need direct access to the KMS key.
Compute Engine uses its service agent to perform the required encryption operations.

## Initial Disk

The first disk was created while CryptoKeyVersion 1 was primary.

Verification showed:

cmek-data
-> cryptoKeyVersions/1

The disk was successfully attached to the VM and mounted.

## Key Rotation

A new key version was created and promoted to primary:

version 1 -> version 2

The existing disk remained associated with:

cryptoKeyVersions/1

This demonstrated that rotating the KMS key does not automatically
re-encrypt existing Persistent Disks.

## New Disk After Rotation

A second Persistent Disk was created after version 2 became primary.

Verification showed:

cmek-data
-> cryptoKeyVersions/1

cmek-data-v2
-> cryptoKeyVersions/2

This demonstrated that new resources use the current primary version,
while existing resources remain associated with the version originally used.

## Lessons Learned

1. CMEK gives the customer control over the encryption key lifecycle.
2. Google services use service agents to access CMEK keys.
3. The Compute Engine Service Agent requires:
   roles/cloudkms.cryptoKeyEncrypterDecrypter
4. Persistent Disks store the specific CryptoKeyVersion used for encryption.
5. Key rotation changes the primary version for future operations.
6. Existing disks are not automatically re-encrypted after rotation.
7. New disks created after rotation use the new primary version.
8. CMEK changes key ownership and operational responsibility compared with Google-managed encryption.
9. Disabling or destroying a required key version can make dependent resources inaccessible.
10. KMS Key Rings and CryptoKeys have special deletion semantics and should use unique names in reusable labs.

## Final Result

CMEK Key: Working
Compute Service Agent IAM: Working
CMEK Disk: Working
VM Attachment: Working
Key Rotation: Working
Old Disk -> Version 1
New Disk -> Version 2

Exercise 7 completed successfully.

---

# Platform Series Completed

Completed exercises:

1. Fleet + External Kubernetes + Unified Access
2. Fleet GitOps & Governance
3. Managed Cloud Service Mesh Foundations
4. Service Mesh Traffic, Reliability & Security
5. Observability & Multi-Cluster Service Mesh
6. Cloud KMS Fundamentals
7. Applied KMS / CMEK

All seven platform exercises completed successfully.

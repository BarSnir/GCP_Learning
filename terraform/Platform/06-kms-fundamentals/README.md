
---

# Exercise 6 - Cloud KMS Fundamentals

## What We Built

- Cloud KMS Key Ring
- Symmetric ENCRYPT_DECRYPT key
- Automatic rotation policy
- Asymmetric signing key
- SOFTWARE protection level

## Symmetric Encryption

Used Cloud KMS to:

- Encrypt plaintext
- Store ciphertext locally
- Decrypt ciphertext
- Verify decrypted content matched the original

The symmetric key material never left Cloud KMS.

## Key Rotation

Created symmetric key version 2 manually.

Changed the primary version from:

version 1 -> version 2

Ciphertext originally encrypted using version 1 was still successfully
decrypted after version 2 became primary.

Lesson:

The primary version is used for new encryption operations.

Old ciphertext remains decryptable while the old key version remains usable.

Rotation does not automatically re-encrypt existing data.

## Asymmetric Signing

Created an RSA asymmetric signing key using:

RSA_SIGN_PKCS1_2048_SHA256

Cloud KMS performed the signing operation using the private key.

The private key never left Cloud KMS.

The public key was exported locally and used with OpenSSL to verify
the signature.

Final result:

Verified OK

## Troubleshooting

### Double Hash During Signing

The first signing attempt failed verification.

The message was manually hashed with SHA-256 and the resulting digest
was then passed to:

gcloud kms asymmetric-sign --digest-algorithm=sha256

The CLI hashed the supplied file again, resulting in a double hash.

Fix:

Pass the original message file when using --digest-algorithm=sha256.

After the fix:

Verified OK

## Lessons Learned

1. Symmetric encryption uses the same logical key for encryption and decryption.
2. Cloud KMS key material is not exposed to the client.
3. CryptoKeys contain one or more CryptoKeyVersions.
4. The primary version is used for new symmetric encryption operations.
5. Key rotation creates a new primary version but does not re-encrypt old data.
6. Old key versions are required to decrypt data encrypted with them.
7. Asymmetric signing keeps the private key inside KMS.
8. Public keys can be exported for external signature verification.
9. Digital signatures provide integrity and authenticity, not encryption.
10. KMS Key Rings and CryptoKeys have special deletion semantics and should use unique names in reusable labs.

## Final Result

Symmetric Encryption: Working
Symmetric Decryption: Working
Key Rotation: Working
Old Ciphertext After Rotation: Working
Asymmetric Signing: Working
External Signature Verification: Working

Exercise 6 completed successfully.

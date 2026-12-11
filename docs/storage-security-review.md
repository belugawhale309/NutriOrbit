# Family diary storage review

**Approved scope, 2026-12-11.** Implement opt-in encrypted vaults on iOS and Android with separate adult-profile passphrases and guardian access to child habit records. Keep the browser diary session-only. The current app still uses session memory on every platform while implementation and real-device verification are pending.

## Assets and access

Diary entries, profile relationships, consent records, future measurements, and exports are sensitive. Catalog records and presentation preferences can use separate public storage. A device owner may share an unlocked phone with another adult or a child. The OS device unlock identifies an authorized device user. Individual adult-profile access needs its own unlock when adults share the same device identity.

Keep standalone adult data in separate encrypted vaults. A guardian vault may contain child habit records with recorded consent. An adult can remove their data, and the guardian can remove the child records under their control. A lock clears the active vault key and visible records from app state. Background and timeout behavior must be checked on real devices.

## Proposed boundary

- Use a reviewed authenticated-encryption library with a random key per vault. Store only authenticated ciphertext in the app sandbox and exclude health records and keys from automatic cloud backup.
- Wrap each vault key with a key derived from a strong profile passphrase and a random salt. Benchmark a reviewed memory-hard KDF against supported mobile devices before locking its parameters. Use the platform keystore or keychain to protect an additional device-local wrapping secret. A device credential or biometric unlock can identify the device user, while the profile passphrase provides the family-profile boundary.
- Use an atomically committed, versioned envelope. Authenticate the vault ID, record schema and version as associated data. Bind each migration to the unlocked vault, validate before replacing the last readable snapshot, and serialize writes within a vault. Treat failed authentication and unknown versions as recoverable errors and preserve the original ciphertext for explicit recovery or deletion.
- Keep the browser diary session-only. Persistent browser storage needs a separate review of same-origin script exposure, cross-tab coordination, backup and recovery, and the effect of an unlocked browser tab on a shared device.
- Keep storage offline and exclude health data, passphrases, and keys from logs and telemetry. User-initiated export needs a separate encrypted archive flow with an explicit destination and recovery instructions.

## Failures and verification

Test that accounts sharing a device cannot switch to another adult vault without that profile's unlock. Cover wrong passphrases, interrupted writes and migrations, denied platform credentials, deleted keys, reinstall, disabled backups, and explicit deletion. Test profile removal and the associated guardian consent through key and data deletion, including retention behavior for any user-created export. Communicate that a lost passphrase or device secret can prevent access. Verify platform behavior on physical iOS and Android devices before allowing real health or family data to be persisted.

This proposal uses logical and cryptographic profile isolation and addresses passive storage disclosure. An unlocked vault is exposed to someone using that profile's active app session. A compromised OS can undermine app-side confidentiality. [OWASP MASVS storage controls](https://mas.owasp.org/MASVS/controls/MASVS-STORAGE-1/) · [Android Keystore](https://developer.android.com/privacy-and-security/keystore) · [Apple Keychain Services](https://developer.apple.com/documentation/security/keychain-services)

## Implemented vault format

The version 1 envelope uses XChaCha20-Poly1305 for a randomly generated vault key wrapper and for each snapshot. Its Argon2id wrapping key uses a random salt, the adult passphrase, and a 32-byte device secret supplied by the platform adapter. The envelope authenticates the vault identifier, version, and separate wrapping and snapshot purposes. The current profile uses 64 MiB, three passes, and four lanes. A synthetic derivation took 1.35 seconds on the Cloud Linux host. The mobile integration must derive keys off the UI isolate and measure latency and peak memory on supported physical devices. [RFC 9106](https://www.rfc-editor.org/rfc/rfc9106.html)

The file layer uses a single owning isolate and serializes writes per path, checks the expected ciphertext, flushes a staged ciphertext file, and renames it into place within the same filesystem. The platform adapter must supply a private no-backup directory. Authentication detects corruption and a vault ID mismatch. An older valid ciphertext can still authenticate. File tests cover application-level write ordering and stale revisions. Power loss and platform filesystem behavior still require device verification.

Platform key provisioning, the typed diary schema, profile unlock and lock UI, lifecycle clearing, and device-level key deletion are pending. The app does not open or write vaults from its diary UI yet.

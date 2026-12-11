import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

final _cipher = Xchacha20.poly1305Aead();
final _kdf = Argon2id(
  parallelism: 4,
  memory: 65536,
  iterations: 3,
  hashLength: 32,
);

const _version = 1;
const _keyBytes = 32;
const _saltBytes = 16;
const _maxPlaintextBytes = 4 * 1024 * 1024;
const _boxOverhead = 24 + 16; // XChaCha20 nonce and Poly1305 tag.
final _vaultIdPattern = RegExp(r'^[a-f0-9]{32}$');

/// Holds the unlocked data key. Platform storage and UI own its lifetime.
final class VaultSession {
  VaultSession._(this.vaultId, this._dataKey, this._salt, this._wrappedKey);

  final String vaultId;
  final SecretKeyData _dataKey;
  final Uint8List _salt;
  final SecretBox _wrappedKey;

  bool get isLocked => _dataKey.hasBeenDestroyed;

  /// Forget this session's key. Callers must also discard plaintext snapshots.
  void lock() => _dataKey.destroy();

  Future<String> seal(Uint8List plaintext) async {
    _requireUnlocked();
    if (plaintext.length > _maxPlaintextBytes) {
      throw ArgumentError('The vault snapshot exceeds the size limit.');
    }
    final copy = Uint8List.fromList(plaintext);
    try {
      final sealed = await _cipher.encrypt(
        copy,
        secretKey: _dataKey,
        aad: _context(vaultId, 'snapshot'),
      );
      _requireUnlocked();
      return jsonEncode({
        'version': _version,
        'vaultId': vaultId,
        'salt': base64Encode(_salt),
        'wrappedKey': base64Encode(_wrappedKey.concatenation()),
        'snapshot': base64Encode(sealed.concatenation()),
      });
    } finally {
      copy.fillRange(0, copy.length, 0);
    }
  }

  void _requireUnlocked() {
    if (isLocked) throw StateError('The vault session is locked.');
  }
}

/// Cryptographic codec for one device-bound profile vault.
///
/// The caller owns [deviceSecret] and must obtain it from secure platform
/// storage. A stored vault must never be opened with a freshly generated secret.
abstract final class VaultEnvelope {
  static const maxEncodedBytes = 6 * 1024 * 1024;
  static bool validId(String id) =>
      id.length == 32 && _vaultIdPattern.hasMatch(id);

  static Future<VaultSession> create({
    required String vaultId,
    required String passphrase,
    required SecretKeyData deviceSecret,
  }) async {
    _validateId(vaultId);
    if (passphrase.runes.length < 16) {
      throw ArgumentError(
        'Use at least 16 characters for the vault passphrase.',
      );
    }
    final randomSalt = SecretKeyData.random(length: _saltBytes);
    final salt = Uint8List.fromList(randomSalt.bytes);
    randomSalt.destroy();
    final wrappingKey = await _derive(passphrase, deviceSecret, salt);
    final dataKey = SecretKeyData.random(length: _keyBytes);
    try {
      final wrapped = await _cipher.encrypt(
        dataKey.bytes,
        secretKey: wrappingKey,
        aad: _context(vaultId, 'data-key'),
      );
      return VaultSession._(vaultId, dataKey, salt, wrapped);
    } catch (_) {
      dataKey.destroy();
      rethrow;
    } finally {
      wrappingKey.destroy();
    }
  }

  /// Authenticates both boxes before returning. The caller owns the plaintext.
  static Future<({VaultSession session, Uint8List plaintext})> open({
    required String vaultId,
    required String passphrase,
    required SecretKeyData deviceSecret,
    required String encoded,
  }) async {
    _validateId(vaultId);
    if (encoded.length > maxEncodedBytes) {
      throw const FormatException('Vault envelope exceeds the size limit.');
    }
    final record = jsonDecode(encoded);
    if (record is! Map<String, dynamic> ||
        record['version'] != _version ||
        record['vaultId'] != vaultId) {
      throw const FormatException(
        'Invalid vault identity or envelope version.',
      );
    }
    final salt = _decode(record['salt'], min: _saltBytes, max: _saltBytes);
    final wrapped = _box(
      _decode(
        record['wrappedKey'],
        min: _keyBytes + _boxOverhead,
        max: _keyBytes + _boxOverhead,
      ),
    );
    final encrypted = _box(
      _decode(
        record['snapshot'],
        min: _boxOverhead,
        max: _maxPlaintextBytes + _boxOverhead,
      ),
    );
    final wrappingKey = await _derive(passphrase, deviceSecret, salt);
    final List<int> keyBytes;
    try {
      keyBytes = await _cipher.decrypt(
        wrapped,
        secretKey: wrappingKey,
        aad: _context(vaultId, 'data-key'),
      );
    } finally {
      wrappingKey.destroy();
    }
    final dataKey = SecretKeyData(
      Uint8List.fromList(keyBytes),
      overwriteWhenDestroyed: true,
    );
    keyBytes.fillRange(0, keyBytes.length, 0);
    try {
      final decrypted = await _cipher.decrypt(
        encrypted,
        secretKey: dataKey,
        aad: _context(vaultId, 'snapshot'),
      );
      try {
        return (
          session: VaultSession._(vaultId, dataKey, salt, wrapped),
          plaintext: Uint8List.fromList(decrypted),
        );
      } finally {
        decrypted.fillRange(0, decrypted.length, 0);
      }
    } catch (_) {
      dataKey.destroy();
      rethrow;
    }
  }

  static Future<SecretKey> _derive(
    String passphrase,
    SecretKeyData deviceSecret,
    Uint8List salt,
  ) async {
    if (passphrase.length > 1024 || deviceSecret.bytes.length != _keyBytes) {
      throw ArgumentError('Invalid vault passphrase or device secret.');
    }
    final passphraseBytes = utf8.encode(passphrase);
    if (passphraseBytes.length > 1024) {
      passphraseBytes.fillRange(0, passphraseBytes.length, 0);
      throw ArgumentError('The passphrase exceeds the UTF-8 size limit.');
    }
    final passphraseKey = SecretKeyData(
      passphraseBytes,
      overwriteWhenDestroyed: true,
    );
    final deviceBytes = Uint8List.fromList(deviceSecret.bytes);
    try {
      return await _kdf.deriveKey(
        secretKey: passphraseKey,
        nonce: salt,
        optionalSecret: deviceBytes,
      );
    } finally {
      passphraseKey.destroy();
      deviceBytes.fillRange(0, deviceBytes.length, 0);
    }
  }
}

SecretBox _box(Uint8List bytes) =>
    SecretBox.fromConcatenation(bytes, nonceLength: 24, macLength: 16);

Uint8List _decode(Object? value, {required int min, required int max}) {
  if (value is! String || value.length > ((max + 2) ~/ 3) * 4) {
    throw const FormatException('Invalid vault envelope field.');
  }
  final data = base64Decode(value);
  if (data.length < min || data.length > max) {
    throw const FormatException('Invalid vault envelope field length.');
  }
  return data;
}

void _validateId(String vaultId) {
  if (!VaultEnvelope.validId(vaultId)) {
    throw ArgumentError('Invalid vault identifier.');
  }
}

List<int> _context(String vaultId, String purpose) =>
    utf8.encode('NutriOrbit/vault/$_version/$vaultId/$purpose');

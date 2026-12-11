import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'vault_envelope.dart';

/// Atomic ciphertext storage for a platform-provided private, no-backup directory.
///
/// The native integration must use one owning isolate and supply a directory
/// provisioned for vaults. This class never writes snapshots in plaintext.
final class NativeVaultFiles {
  NativeVaultFiles(Directory directory) : _directory = directory.absolute;

  final Directory _directory;
  static final _pending = <String, Future<void>>{};

  File _file(String vaultId) {
    if (!VaultEnvelope.validId(vaultId)) {
      throw ArgumentError('Invalid vault identifier.');
    }
    return File.fromUri(_directory.uri.resolve('$vaultId.vault'));
  }

  Future<String?> read(String vaultId) => _read(_file(vaultId));

  Future<String> create(VaultSession session, Uint8List snapshot) =>
      _write(session, snapshot, expected: null);

  Future<String> replace(
    VaultSession session,
    Uint8List snapshot, {
    required String expected,
  }) => _write(session, snapshot, expected: expected);

  Future<String> _write(
    VaultSession session,
    Uint8List snapshot, {
    required String? expected,
  }) async {
    final encoded = await session.seal(snapshot);
    final target = _file(session.vaultId);
    return _serialized(target, () async {
      final current = await _read(target);
      _requireCurrent(session, current, expected);
      await _directory.create(recursive: true);
      final staging = await _directory.createTemp('.vault-');
      try {
        final temporary = File.fromUri(staging.uri.resolve('snapshot'));
        await temporary.writeAsString(encoded, flush: true);
        _requireCurrent(session, current, expected);
        await temporary.rename(target.path);
      } finally {
        try {
          await staging.delete(recursive: true);
        } on FileSystemException {
          // A staging directory contains ciphertext only. A cleanup error
          // must not change the result of the atomic rename.
        }
      }
      return encoded;
    });
  }

  Future<void> delete(VaultSession session, {required String expected}) {
    final target = _file(session.vaultId);
    return _serialized(target, () async {
      _requireCurrent(session, await _read(target), expected);
      await target.delete();
      session.lock();
    });
  }

  Future<String?> _read(File target) async {
    final RandomAccessFile handle;
    try {
      handle = await target.open();
    } on PathNotFoundException {
      return null;
    }
    try {
      if (await handle.length() > VaultEnvelope.maxEncodedBytes) {
        throw const FormatException('Vault file exceeds the size limit.');
      }
      final bytes = await handle.read(VaultEnvelope.maxEncodedBytes + 1);
      if (bytes.length > VaultEnvelope.maxEncodedBytes) {
        throw const FormatException('Vault file exceeds the size limit.');
      }
      return utf8.decode(bytes);
    } finally {
      await handle.close();
    }
  }

  void _requireCurrent(
    VaultSession session,
    String? current,
    String? expected,
  ) {
    if (session.isLocked) throw StateError('The vault session is locked.');
    if (current != expected) {
      throw StateError(
        'The stored vault has changed. Reopen it before writing.',
      );
    }
  }

  Future<T> _serialized<T>(File target, Future<T> Function() action) {
    final path = target.path;
    final previous = _pending[path] ?? Future<void>.value();
    final result = previous.then((_) => action());
    late final Future<void> completed;
    completed = result
        .then<void>((_) {}, onError: (Object _, StackTrace _) {})
        .whenComplete(() {
          if (identical(_pending[path], completed)) _pending.remove(path);
        });
    _pending[path] = completed;
    return result;
  }
}

import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_orbit/security/native_vault_files.dart';
import 'package:nutri_orbit/security/vault_envelope.dart';

void main() {
  test(
    'native files commit one ciphertext revision and reject stale retries',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'nutriorbit-vault-test-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final store = NativeVaultFiles(directory);
      const id = '0123456789abcdef0123456789abcdef';
      final deviceSecret = SecretKeyData.random(length: 32);
      addTearDown(deviceSecret.destroy);
      const passphrase = 'synthetic file vault passphrase';
      final session = await VaultEnvelope.create(
        vaultId: id,
        passphrase: passphrase,
        deviceSecret: deviceSecret,
      );
      addTearDown(session.lock);

      expect(await store.read(id), isNull);
      final original = await store.create(
        session,
        Uint8List.fromList([1, 2, 3]),
      );
      await expectLater(
        store.create(session, Uint8List.fromList([5])),
        throwsStateError,
      );

      Future<Object> attempt(NativeVaultFiles instance, int value) async {
        try {
          return await instance.replace(
            session,
            Uint8List.fromList([value]),
            expected: original,
          );
        } on StateError catch (error) {
          return error;
        }
      }

      final competing = await Future.wait([
        attempt(store, 10),
        attempt(NativeVaultFiles(directory), 20),
      ]);
      final committed = competing.whereType<String>().single;
      expect(competing.whereType<StateError>(), hasLength(1));
      expect(await store.read(id), committed);
      expect(await directory.list().length, 1);

      final opened = await VaultEnvelope.open(
        vaultId: id,
        deviceSecret: deviceSecret,
        passphrase: passphrase,
        encoded: committed,
      );
      addTearDown(opened.session.lock);
      expect(opened.plaintext.single, anyOf(10, 20));
      opened.plaintext.fillRange(0, opened.plaintext.length, 0);
      await expectLater(
        store.delete(opened.session, expected: original),
        throwsStateError,
      );
      expect(await store.read(id), committed);
      await store.delete(opened.session, expected: committed);
      expect(opened.session.isLocked, isTrue);
      expect(await store.read(id), isNull);
      expect(await directory.list().isEmpty, isTrue);
    },
  );
}

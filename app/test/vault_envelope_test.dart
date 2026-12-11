import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_orbit/security/vault_envelope.dart';

const _id = '0123456789abcdef0123456789abcdef';
const _otherId = 'fedcba9876543210fedcba9876543210';
const _passphrase = 'synthetic strong passphrase';

void main() {
  test(
    'vault snapshots are authenticated, randomized and locked independently',
    () async {
      final deviceSecret = SecretKeyData.random(length: 32);
      addTearDown(deviceSecret.destroy);
      final original = await VaultEnvelope.create(
        vaultId: _id,
        passphrase: _passphrase,
        deviceSecret: deviceSecret,
      );
      addTearDown(original.lock);
      final plaintext = Uint8List.fromList(
        utf8.encode('synthetic family diary'),
      );
      final first = await original.seal(plaintext);
      final second = await original.seal(plaintext);
      expect(first, isNot(contains('synthetic family diary')));
      expect(
        jsonDecode(first)['snapshot'],
        isNot(jsonDecode(second)['snapshot']),
      );
      expect(jsonDecode(first)['wrappedKey'], jsonDecode(second)['wrappedKey']);

      original.lock();
      expect(original.isLocked, isTrue);
      await expectLater(original.seal(plaintext), throwsStateError);

      final opened = await VaultEnvelope.open(
        vaultId: _id,
        passphrase: _passphrase,
        deviceSecret: deviceSecret,
        encoded: second,
      );
      addTearDown(opened.session.lock);
      expect(opened.plaintext, plaintext);
      expect(opened.session.isLocked, isFalse);
      opened.plaintext.fillRange(0, opened.plaintext.length, 0);
    },
  );

  test(
    'wrong credentials, transplanted metadata, tampering and unknown versions fail closed',
    () async {
      final deviceSecret = SecretKeyData.random(length: 32);
      final wrongDevice = SecretKeyData.random(length: 32);
      addTearDown(deviceSecret.destroy);
      addTearDown(wrongDevice.destroy);
      final original = await VaultEnvelope.create(
        vaultId: _id,
        passphrase: _passphrase,
        deviceSecret: deviceSecret,
      );
      addTearDown(original.lock);
      final encoded = await original.seal(Uint8List.fromList([1, 2, 3]));
      Future<({VaultSession session, Uint8List plaintext})> open({
        String id = _id,
        String passphrase = _passphrase,
        SecretKeyData? secret,
        String? envelope,
      }) => VaultEnvelope.open(
        vaultId: id,
        passphrase: passphrase,
        deviceSecret: secret ?? deviceSecret,
        encoded: envelope ?? encoded,
      );
      final authError = throwsA(isA<SecretBoxAuthenticationError>());
      await expectLater(
        open(passphrase: 'wrong profile passphrase'),
        authError,
      );
      await expectLater(open(secret: wrongDevice), authError);
      await expectLater(open(id: _otherId), throwsFormatException);

      final metadata = jsonDecode(encoded) as Map<String, dynamic>;
      final transplanted = {...metadata, 'vaultId': _otherId};
      await expectLater(
        open(id: _otherId, envelope: jsonEncode(transplanted)),
        authError,
      );
      await expectLater(
        open(envelope: jsonEncode({...metadata, 'version': 2})),
        throwsFormatException,
      );

      final bytes = base64Decode(metadata['snapshot'] as String);
      bytes[bytes.length - 1] ^= 1;
      final tampered = {...metadata, 'snapshot': base64Encode(bytes)};
      await expectLater(open(envelope: jsonEncode(tampered)), authError);
    },
  );
}

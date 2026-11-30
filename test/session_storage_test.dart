import 'package:fintech_wallet/core/security/session_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final session = Session(
    accessToken: 'access-123',
    refreshToken: 'refresh-456',
    expiresAt: DateTime.utc(2030, 1, 1),
  );

  late SecureSessionStorage storage;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    storage = SecureSessionStorage();
  });

  test('returns null when nothing is stored', () async {
    expect(await storage.read(), isNull);
  });

  test('round-trips a session', () async {
    await storage.save(session);
    final restored = await storage.read();

    expect(restored?.accessToken, 'access-123');
    expect(restored?.refreshToken, 'refresh-456');
    expect(restored?.expiresAt, DateTime.utc(2030, 1, 1));
  });

  test('clear removes the session', () async {
    await storage.save(session);
    await storage.clear();
    expect(await storage.read(), isNull);
  });

  test('partial data is treated as logged out and wiped', () async {
    FlutterSecureStorage.setMockInitialValues(
        {'session.access_token': 'orphan'});
    storage = SecureSessionStorage();

    expect(await storage.read(), isNull);
    expect(await const FlutterSecureStorage().read(key: 'session.access_token'),
        isNull);
  });

  test('toString never leaks tokens', () {
    expect(session.toString(), isNot(contains('access-123')));
    expect(session.toString(), isNot(contains('refresh-456')));
  });

  test('isExpired', () {
    expect(session.isExpired(DateTime.utc(2029)), isFalse);
    expect(session.isExpired(DateTime.utc(2030, 1, 1)), isTrue);
  });
}

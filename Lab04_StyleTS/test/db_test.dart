import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:style_ts/database.dart';
import 'package:style_ts/models.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  late AppDatabase store;
  setUp(() async => store = await AppDatabase.open(inMemoryDatabasePath));
  tearDown(() => store.close());
  final photo = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

  test('register, login, invalid password, duplicate email', () async {
    final u = await store.register('Demo@Test.com', 'secret1');
    expect(u.email, 'demo@test.com');
    expect((await store.login('demo@test.com', 'secret1')).id, u.id);
    expect(
      () => store.login('demo@test.com', 'wrong'),
      throwsA(isA<AuthException>()),
    );
    expect(
      () => store.register('demo@test.com', 'secret1'),
      throwsA(isA<AuthException>()),
    );
  });

  test('aesthetic is persisted on login', () async {
    final u = await store.register('a@b.com', 'secret1');
    await store.setAesthetic(u.id, 'rock_punk');
    expect((await store.login('a@b.com', 'secret1')).aesthetic, 'rock_punk');
  });

  test('outfits are user scoped and photo bytes roundtrip', () async {
    final a = await store.register('a@b.com', 'secret1');
    final b = await store.register('b@b.com', 'secret1');
    final id = await store.addOutfit(
      userId: a.id,
      category: 'y2k',
      title: 'Look',
      image: photo,
    );
    await store.addOutfit(
      userId: a.id,
      category: 'grunge',
      title: '',
      image: photo,
    );
    expect((await store.outfits(a.id)).length, 2);
    expect((await store.outfits(a.id, category: 'y2k')).single.image, photo);
    expect((await store.outfits(b.id)).isEmpty, isTrue);
    await store.deleteOutfit(b.id, id);
    expect((await store.outfits(a.id)).length, 2);
    await store.deleteOutfit(a.id, id);
    expect((await store.outfits(a.id)).length, 1);
    expect(
      (await store.outfits(a.id, category: 'grunge')).single.title,
      'Untitled fit',
    );
  });
}

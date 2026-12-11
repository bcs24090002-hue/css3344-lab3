import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'models.dart';

late final AppDatabase db;

class AppDatabase {
  AppDatabase._(this._db);
  final Database _db;

  static Future<AppDatabase> open([String? path]) async {
    path ??= join(await getDatabasesPath(), 'styles.db');
    final d = await openDatabase(
      path,
      version: 1,
      onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
      onCreate: (d, v) async {
        await d.execute(
          'CREATE TABLE users(id INTEGER PRIMARY KEY AUTOINCREMENT,email TEXT NOT NULL UNIQUE,password_hash TEXT NOT NULL,salt TEXT NOT NULL,aesthetic TEXT,created_at TEXT NOT NULL)',
        );
        await d.execute(
          'CREATE TABLE outfits(id INTEGER PRIMARY KEY AUTOINCREMENT,user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,category TEXT NOT NULL,title TEXT NOT NULL,notes TEXT NOT NULL DEFAULT \'\',image BLOB NOT NULL,created_at TEXT NOT NULL)',
        );
        await d.execute(
          'CREATE INDEX idx_outfits_user ON outfits(user_id,category)',
        );
      },
    );
    return AppDatabase._(d);
  }

  Future<void> close() => _db.close();
  static String _salt() =>
      base64Encode(List<int>.generate(16, (_) => Random.secure().nextInt(256)));
  static String _hash(String password, String salt) {
    List<int> bytes = utf8.encode('$salt:$password');
    for (var i = 0; i < 10000; i++) {
      bytes = sha256.convert(bytes).bytes;
    }
    return base64Encode(bytes);
  }

  static bool _same(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  Future<User> register(String email, String password) async {
    email = email.trim().toLowerCase();
    if (!_email.hasMatch(email)) {
      throw AuthException('Please enter a valid email.');
    }
    if (password.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }
    final exists = await _db.query(
      'users',
      columns: ['id'],
      where: 'email = ?',
      whereArgs: [email],
    );
    if (exists.isNotEmpty) {
      throw AuthException('That email is already registered.');
    }
    final salt = _salt();
    final id = await _db.insert('users', {
      'email': email,
      'password_hash': _hash(password, salt),
      'salt': salt,
      'aesthetic': null,
      'created_at': DateTime.now().toIso8601String(),
    });
    return User(id, email, null);
  }

  Future<User> login(String email, String password) async {
    email = email.trim().toLowerCase();
    final rows = await _db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (rows.isEmpty) throw AuthException('Wrong email or password.');
    final r = rows.first;
    if (!_same(
      _hash(password, r['salt'] as String),
      r['password_hash'] as String,
    )) {
      throw AuthException('Wrong email or password.');
    }
    return User(r['id'] as int, email, r['aesthetic'] as String?);
  }

  Future<void> setAesthetic(int userId, String id) async {
    if (aestheticById(id) == null) throw ArgumentError('Unknown style');
    await _db.update(
      'users',
      {'aesthetic': id},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> addOutfit({
    required int userId,
    required String category,
    required String title,
    String notes = '',
    required Uint8List image,
  }) => _db.insert('outfits', {
    'user_id': userId,
    'category': category,
    'title': title.trim().isEmpty ? 'Untitled fit' : title.trim(),
    'notes': notes.trim(),
    'image': image,
    'created_at': DateTime.now().toIso8601String(),
  });
  Future<List<Outfit>> outfits(int userId, {String? category}) async {
    final rows = await _db.query(
      'outfits',
      where: category == null ? 'user_id = ?' : 'user_id = ? AND category = ?',
      whereArgs: category == null ? [userId] : [userId, category],
      orderBy: 'id DESC',
    );
    return rows
        .map(
          (r) => Outfit(
            id: r['id'] as int,
            userId: r['user_id'] as int,
            category: r['category'] as String,
            title: r['title'] as String,
            notes: r['notes'] as String,
            image: r['image'] as Uint8List,
            createdAt: r['created_at'] as String,
          ),
        )
        .toList();
  }

  Future<void> deleteOutfit(int userId, int outfitId) => _db.delete(
    'outfits',
    where: 'id = ? AND user_id = ?',
    whereArgs: [outfitId, userId],
  );
}

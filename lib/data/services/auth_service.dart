import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String avatarInitial;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarInitial,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'avatar_initial': avatarInitial,
    'created_at': createdAt.toIso8601String(),
  };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    id: map['id'] as String,
    name: map['name'] as String,
    email: map['email'] as String,
    avatarInitial: map['avatar_initial'] as String,
    createdAt: DateTime.parse(map['created_at'] as String),
  );
}

class AuthService {
  static const String _keyLoggedIn = 'is_logged_in';
  static const String _keyUserId = 'current_user_id';
  static const String _dbName = 'auth.db';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password_hash TEXT NOT NULL,
            avatar_initial TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final db = await database;

      final existing = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email.toLowerCase().trim()],
      );

      if (existing.isNotEmpty) {
        return AuthResult(success: false, error: 'Email đã được đăng ký');
      }

      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final passwordHash = _hashPassword(password);
      final initial = name.trim().isNotEmpty
          ? name.trim()[0].toUpperCase()
          : email.trim()[0].toUpperCase();

      final user = {
        'id': id,
        'name': name.trim(),
        'email': email.toLowerCase().trim(),
        'password_hash': passwordHash,
        'avatar_initial': initial,
        'created_at': DateTime.now().toIso8601String(),
      };

      await db.insert('users', user);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLoggedIn, true);
      await prefs.setString(_keyUserId, id);

      return AuthResult(
        success: true,
        user: UserModel(
          id: id,
          name: name.trim(),
          email: email.toLowerCase().trim(),
          avatarInitial: initial,
          createdAt: DateTime.now(),
        ),
      );
    } catch (e) {
      return AuthResult(success: false, error: 'Lỗi đăng ký: $e');
    }
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final db = await database;
      final passwordHash = _hashPassword(password);

      final results = await db.query(
        'users',
        where: 'email = ? AND password_hash = ?',
        whereArgs: [email.toLowerCase().trim(), passwordHash],
      );

      if (results.isEmpty) {
        return AuthResult(
          success: false,
          error: 'Email hoặc mật khẩu không đúng',
        );
      }

      final userData = results.first;
      final user = UserModel.fromMap(userData);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLoggedIn, true);
      await prefs.setString(_keyUserId, user.id);

      return AuthResult(success: true, user: user);
    } catch (e) {
      return AuthResult(success: false, error: 'Lỗi đăng nhập: $e');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, false);
    await prefs.remove(_keyUserId);
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool(_keyLoggedIn) ?? false;
      if (!isLoggedIn) return null;

      final userId = prefs.getString(_keyUserId);
      if (userId == null) return null;

      final db = await database;
      final results = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );

      if (results.isEmpty) return null;
      return UserModel.fromMap(results.first);
    } catch (e) {
      return null;
    }
  }

  Future<bool> checkEmailExists({required String email}) async {
    final db = await database;
    final results = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.toLowerCase().trim()],
    );
    return results.isNotEmpty;
  }

  String generateOtp() {
    final random = Random.secure();
    return List.generate(6, (_) => random.nextInt(10)).join();
  }

  Future<AuthResult> resetPasswordWithNew({
    required String email,
    required String newPassword,
  }) async {
    try {
      final db = await database;
      final newPasswordHash = _hashPassword(newPassword);
      await db.update(
        'users',
        {'password_hash': newPasswordHash},
        where: 'email = ?',
        whereArgs: [email.toLowerCase().trim()],
      );
      return AuthResult(success: true);
    } catch (e) {
      return AuthResult(success: false, error: 'Lỗi đặt lại mật khẩu: $e');
    }
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }
}

class AuthResult {
  final bool success;
  final UserModel? user;
  final String? error;

  const AuthResult({required this.success, this.user, this.error});
}

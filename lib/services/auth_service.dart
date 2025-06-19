import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/department.dart';
import 'database_service.dart';

class AuthService {
  static final AuthService instance = AuthService._init();
  AuthService._init();

  static const String _userIdKey = 'user_id';
  static const String _userEmailKey = 'user_email';

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_userIdKey);
  }

  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_userIdKey);
    
    if (userId == null) return null;

    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  Future<List<Department>> getDepartments() async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query('departments', orderBy: 'level, name');
    return maps.map((map) => Department.fromMap(map)).toList();
  }

  Future<List<Department>> getDepartmentsByLevel(int level) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'departments',
      where: 'level = ?',
      whereArgs: [level],
      orderBy: 'name',
    );
    return maps.map((map) => Department.fromMap(map)).toList();
  }

  Future<List<Department>> getChildDepartments(int parentId) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'departments',
      where: 'parent_id = ?',
      whereArgs: [parentId],
      orderBy: 'name',
    );
    return maps.map((map) => Department.fromMap(map)).toList();
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<User?> login(String email, String password) async {
    final db = await DatabaseService.instance.database;
    final hashedPassword = _hashPassword(password);
    
    final maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, hashedPassword],
    );

    if (maps.isEmpty) return null;

    final user = User.fromMap(maps.first);
    await _saveUserSession(user);
    return user;
  }

  Future<User?> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required UserRole role,
    required int departmentId,
  }) async {
    final db = await DatabaseService.instance.database;
    
    // Vérifier si l'email existe déjà
    final existingUser = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (existingUser.isNotEmpty) {
      throw Exception('Un utilisateur avec cet email existe déjà');
    }

    final hashedPassword = _hashPassword(password);
    final now = DateTime.now();

    final user = User(
      email: email,
      password: hashedPassword,
      firstName: firstName,
      lastName: lastName,
      role: role,
      departmentId: departmentId,
      createdAt: now,
      updatedAt: now,
    );

    final id = await db.insert('users', user.toMap());
    final newUser = user.copyWith(id: id);
    
    await _saveUserSession(newUser);
    return newUser;
  }

  Future<void> _saveUserSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userIdKey, user.id!);
    await prefs.setString(_userEmailKey, user.email);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.remove(_userEmailKey);
  }

  Future<Department?> getDepartmentById(int id) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'departments',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return Department.fromMap(maps.first);
  }

  Future<String> getDepartmentFullPath(int departmentId) async {
    final department = await getDepartmentById(departmentId);
    if (department == null) return '';

    List<String> path = [department.name];
    
    int? currentParentId = department.parentId;
    while (currentParentId != null) {
      final parent = await getDepartmentById(currentParentId);
      if (parent == null) break;
      path.insert(0, parent.name);
      currentParentId = parent.parentId;
    }

    return path.join(' > ');
  }
}

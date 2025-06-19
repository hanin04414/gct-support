import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gct_support.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Table des départements avec hiérarchie
    await db.execute('''
      CREATE TABLE departments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        parent_id INTEGER,
        level INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (parent_id) REFERENCES departments (id)
      )
    ''');

    // Table des utilisateurs
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        role TEXT NOT NULL CHECK (role IN ('employee', 'chef')),
        department_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (department_id) REFERENCES departments (id)
      )
    ''');

    // Table des tickets
    await db.execute('''
      CREATE TABLE tickets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        status TEXT NOT NULL CHECK (status IN ('open', 'inProgress', 'resolved', 'closed')),
        priority TEXT NOT NULL CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
        user_id INTEGER NOT NULL,
        department_id INTEGER NOT NULL,
        image_path TEXT,
        audio_path TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (department_id) REFERENCES departments (id)
      )
    ''');

    // Table des réponses
    await db.execute('''
      CREATE TABLE responses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ticket_id INTEGER NOT NULL,
        user_id INTEGER,
        content TEXT NOT NULL,
        response_type TEXT NOT NULL CHECK (response_type IN ('gemini', 'chef')),
        audio_path TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (ticket_id) REFERENCES tickets (id),
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Table des documents PDF
    await db.execute('''
      CREATE TABLE pdf_documents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        file_path TEXT NOT NULL,
        department_id INTEGER NOT NULL,
        uploaded_by INTEGER NOT NULL,
        file_size INTEGER,
        created_at TEXT NOT NULL,
        FOREIGN KEY (department_id) REFERENCES departments (id),
        FOREIGN KEY (uploaded_by) REFERENCES users (id)
      )
    ''');

    // Insérer la structure organisationnelle
    await _insertDepartmentStructure(db);
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Ajouter les nouvelles colonnes aux tables existantes
      await db.execute('ALTER TABLE tickets ADD COLUMN image_path TEXT');
      await db.execute('ALTER TABLE tickets ADD COLUMN audio_path TEXT');
      await db.execute('ALTER TABLE responses ADD COLUMN audio_path TEXT');

      // Créer la nouvelle table des documents PDF
      await db.execute('''
        CREATE TABLE pdf_documents (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT,
          file_path TEXT NOT NULL,
          department_id INTEGER NOT NULL,
          uploaded_by INTEGER NOT NULL,
          file_size INTEGER,
          created_at TEXT NOT NULL,
          FOREIGN KEY (department_id) REFERENCES departments (id),
          FOREIGN KEY (uploaded_by) REFERENCES users (id)
        )
      ''');
    }
  }

  Future _insertDepartmentStructure(Database db) async {
    // Directions principales (niveau 1)
    await db.insert('departments', {
      'name': 'Direction Technique',
      'parent_id': null,
      'level': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('departments', {
      'name': 'Direction Administrative',
      'parent_id': null,
      'level': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('departments', {
      'name': 'Direction Informatique',
      'parent_id': null,
      'level': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    final dirFinanciere = await db.insert('departments', {
      'name': 'Direction Financière',
      'parent_id': null,
      'level': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    // Services sous Direction Financière (niveau 2)
    final serviceComptaGen = await db.insert('departments', {
      'name': 'Service Comptabilité Générale',
      'parent_id': dirFinanciere,
      'level': 2,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('departments', {
      'name': 'Service Comptabilité Analytique',
      'parent_id': dirFinanciere,
      'level': 2,
      'created_at': DateTime.now().toIso8601String(),
    });

    final serviceTresorerie = await db.insert('departments', {
      'name': 'Service Trésorerie',
      'parent_id': dirFinanciere,
      'level': 2,
      'created_at': DateTime.now().toIso8601String(),
    });

    // Sous-sections sous Comptabilité Générale (niveau 3)
    await db.insert('departments', {
      'name': 'B.S.F',
      'parent_id': serviceComptaGen,
      'level': 3,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('departments', {
      'name': 'DCDCIMPUTATION',
      'parent_id': serviceComptaGen,
      'level': 3,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('departments', {
      'name': 'Gestion d\'Immobilisation',
      'parent_id': serviceComptaGen,
      'level': 3,
      'created_at': DateTime.now().toIso8601String(),
    });

    // Sous-sections sous Trésorerie (niveau 3)
    await db.insert('departments', {
      'name': 'Règlement Fournisseur',
      'parent_id': serviceTresorerie,
      'level': 3,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('departments', {
      'name': 'Gestion de la Trésorerie',
      'parent_id': serviceTresorerie,
      'level': 3,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}


import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('tasks.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId TEXT NOT NULL,
            title TEXT NOT NULL,
            subject TEXT NOT NULL,
            description TEXT NOT NULL,
            priority TEXT NOT NULL,
            deadline TEXT NOT NULL,
            isCompleted INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          final user = FirebaseAuth.instance.currentUser;

          if (user == null) {
            throw Exception(
              'Silakan login terlebih dahulu untuk memperbarui database.',
            );
          }

          await db.execute(
            'ALTER TABLE tasks ADD COLUMN userId TEXT',
          );

          await db.update(
            'tasks',
            {'userId': user.uid},
            where: 'userId IS NULL',
          );
        }
      },
    );
  }

  Future<int> insertTask(Task task) async {
    final db = await database;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    final data = task.toJson();
    data['userId'] = user.uid;

    return await db.insert('tasks', data);
  }

  Future<List<Task>> getTasks() async {
    final db = await database;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return [];
    }

    final result = await db.query(
      'tasks',
      where: 'userId = ?',
      whereArgs: [user.uid],
      orderBy: 'deadline ASC',
    );

    return result.map((json) => Task.fromJson(json)).toList();
  }

  Future<int> updateTask(Task task) async {
    final db = await database;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    final data = task.toJson();
    data.remove('userId');

    return await db.update(
      'tasks',
      data,
      where: 'id = ? AND userId = ?',
      whereArgs: [task.id, user.uid],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    return await db.delete(
      'tasks',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, user.uid],
    );
  }
}

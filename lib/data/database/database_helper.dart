import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/post.dart';
import '../../core/constants/app_constants.dart'; // If you have AppConstants here

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.tableName} (
        ${AppConstants.fieldId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${AppConstants.fieldTitle} TEXT NOT NULL,
        ${AppConstants.fieldContent} TEXT NOT NULL,
        ${AppConstants.fieldAuthor} TEXT NOT NULL,
        ${AppConstants.fieldCreatedAt} TEXT NOT NULL,
        ${AppConstants.fieldUpdatedAt} TEXT
      )
    ''');
  }

  // ✅ CRUD Methods expected by PostProvider

  Future<List<Post>> getAllPosts() async {
    final db = await database;
    final maps = await db.query(AppConstants.tableName, orderBy: '${AppConstants.fieldCreatedAt} DESC');
    return maps.map((map) => Post.fromMap(map)).toList();
  }

  Future<Post?> getPost(int id) async {
    final db = await database;
    final maps = await db.query(
      AppConstants.tableName,
      where: '${AppConstants.fieldId} = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Post.fromMap(maps.first);
  }

  Future<int> insertPost(Post post) async {
    final db = await database;
    return await db.insert(AppConstants.tableName, post.toMap());
  }

  Future<int> updatePost(Post post) async {
    if (post.id == null) return 0;
    final db = await database;
    return await db.update(
      AppConstants.tableName,
      post.toMap(),
      where: '${AppConstants.fieldId} = ?',
      whereArgs: [post.id],
    );
  }

  Future<int> deletePost(int id) async {
    final db = await database;
    return await db.delete(
      AppConstants.tableName,
      where: '${AppConstants.fieldId} = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
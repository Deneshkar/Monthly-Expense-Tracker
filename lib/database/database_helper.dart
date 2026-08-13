import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';
import '../models/loan.dart';
import '../models/user.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expenses.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 6,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const doubleType = 'REAL NOT NULL';

    await db.execute('''
CREATE TABLE expenses (
  id $idType,
  userId INTEGER,
  amount $doubleType,
  category $textType,
  description $textType,
  date $textType,
  createdAt $textType
  )
''');

    await db.execute('''
CREATE TABLE loans (
  id $idType,
  userId INTEGER,
  name $textType,
  amount $doubleType,
  paidAmount REAL DEFAULT 0.0,
  date $textType,
  reason TEXT,
  type $textType,
  isRepaid INTEGER DEFAULT 0
  )
''');

    await db.execute('''
CREATE TABLE users (
  id $idType,
  username $textType,
  email TEXT NOT NULL UNIQUE,
  password $textType
  )
''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
CREATE TABLE loans (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  amount REAL NOT NULL,
  date TEXT NOT NULL,
  reason TEXT,
  type TEXT NOT NULL
  )
''');
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE loans ADD COLUMN isRepaid INTEGER DEFAULT 0');
    }
    if (oldVersion < 4) {
      await db.execute('''
CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  password TEXT NOT NULL
  )
''');
    }
    if (oldVersion < 5) {
      await db.execute('ALTER TABLE expenses ADD COLUMN userId INTEGER DEFAULT 1');
      await db.execute('ALTER TABLE loans ADD COLUMN userId INTEGER DEFAULT 1');
    }
    if (oldVersion < 6) {
      await db.execute('ALTER TABLE loans ADD COLUMN paidAmount REAL DEFAULT 0.0');
    }
  }

  // Create (Add)
  Future<Expense> create(Expense expense) async {
    final db = await instance.database;
    final id = await db.insert('expenses', expense.toMap());
    return expense.copyWith(id: id);
  }

  // Read (Get All)
  Future<List<Expense>> readAllExpenses(int userId) async {
    final db = await instance.database;
    const orderBy = 'date DESC, createdAt DESC';
    final result = await db.query(
      'expenses',
      where: 'userId = ? OR userId IS NULL',
      whereArgs: [userId],
      orderBy: orderBy
    );
    return result.map((json) => Expense.fromMap(json)).toList();
  }

  // Read (Get by Month and Year)
  Future<List<Expense>> readExpensesByMonth(int year, int month, int userId) async {
    final db = await instance.database;
    final startDate = DateTime(year, month, 1).toIso8601String();
    
    // Calculate the start of the next month
    final nextMonth = month == 12 ? 1 : month + 1;
    final nextYear = month == 12 ? year + 1 : year;
    final endDate = DateTime(nextYear, nextMonth, 1).toIso8601String();

    final result = await db.query(
      'expenses',
      where: '(userId = ? OR userId IS NULL) AND date >= ? AND date < ?',
      whereArgs: [userId, startDate, endDate],
      orderBy: 'date DESC',
    );
    return result.map((json) => Expense.fromMap(json)).toList();
  }

  // Update
  Future<int> update(Expense expense) async {
    final db = await instance.database;
    return db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  // Delete
  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Clear all data for a specific user (Requested in Settings)
  Future<void> clearAll(int userId) async {
    final db = await instance.database;
    await db.delete('expenses', where: 'userId = ? OR userId IS NULL', whereArgs: [userId]);
  }

  // Close database
  Future close() async {
    final db = await instance.database;
    db.close();
  }

  // --- LOANS CRUD ---

  Future<Loan> createLoan(Loan loan) async {
    final db = await instance.database;
    final id = await db.insert('loans', loan.toMap());
    return loan.copyWith(id: id);
  }

  Future<List<Loan>> readAllLoans(int userId) async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query(
      'loans',
      where: 'userId = ? OR userId IS NULL',
      whereArgs: [userId],
      orderBy: orderBy
    );
    return result.map((json) => Loan.fromMap(json)).toList();
  }

  Future<int> updateLoan(Loan loan) async {
    final db = await instance.database;
    return db.update(
      'loans',
      loan.toMap(),
      where: 'id = ?',
      whereArgs: [loan.id],
    );
  }

  Future<int> deleteLoan(int id) async {
    final db = await instance.database;
    return await db.delete(
      'loans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- USER CRUD ---

  Future<User> createUser(User user) async {
    final db = await instance.database;
    final id = await db.insert('users', user.toMap());
    return user.copyWith(id: id);
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  Future<User?> loginUser(String email, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  Future<int> updateUser(User user) async {
    final db = await instance.database;
    return db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }
}

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';
import '../models/loan.dart';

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
      version: 2,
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
  name $textType,
  amount $doubleType,
  date $textType,
  reason TEXT,
  type $textType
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
  }

  // Create (Add)
  Future<Expense> create(Expense expense) async {
    final db = await instance.database;
    final id = await db.insert('expenses', expense.toMap());
    return expense.copyWith(id: id);
  }

  // Read (Get All)
  Future<List<Expense>> readAllExpenses() async {
    final db = await instance.database;
    const orderBy = 'date DESC, createdAt DESC';
    final result = await db.query('expenses', orderBy: orderBy);
    return result.map((json) => Expense.fromMap(json)).toList();
  }

  // Read (Get by Month and Year)
  Future<List<Expense>> readExpensesByMonth(int year, int month) async {
    final db = await instance.database;
    final startDate = DateTime(year, month, 1).toIso8601String();
    
    // Calculate the start of the next month
    final nextMonth = month == 12 ? 1 : month + 1;
    final nextYear = month == 12 ? year + 1 : year;
    final endDate = DateTime(nextYear, nextMonth, 1).toIso8601String();

    final result = await db.query(
      'expenses',
      where: 'date >= ? AND date < ?',
      whereArgs: [startDate, endDate],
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

  // Clear all data (Requested in Settings)
  Future<void> clearAll() async {
    final db = await instance.database;
    await db.delete('expenses');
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

  Future<List<Loan>> readAllLoans() async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query('loans', orderBy: orderBy);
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
}

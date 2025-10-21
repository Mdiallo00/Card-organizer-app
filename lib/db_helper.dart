import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'cards.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE folders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        timestamp TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE cards(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        suit TEXT NOT NULL,
        imageUrl TEXT,
        folderId INTEGER,
        FOREIGN KEY (folderId) REFERENCES folders(id) ON DELETE CASCADE
      )
    ''');

    // Prepopulate folders
    final suits = ['Hearts', 'Spades', 'Diamonds', 'Clubs'];
    for (var suit in suits) {
      await db.insert('folders', {
        'name': suit,
        'timestamp': DateTime.now().toIso8601String(),
      });
    }

    // Prepopulate sample cards (for demo)
    // Prepopulate sample cards using Deck of Cards API images

    // Prepopulate sample cards using Deck of Cards API images
//final suits = ['Hearts', 'Spades', 'Diamonds', 'Clubs'];

for (var suit in suits) {
  for (int i = 1; i <= 13; i++) {
    // Convert number to card code
    String code;
    if (i == 1) {
      code = 'A';
    } else if (i == 11) {
      code = 'J';
    } else if (i == 12) {
      code = 'Q';
    } else if (i == 13) {
      code = 'K';
    } else {
      code = i.toString();
    }

    // Suit code: H, S, D, C
    String shortSuit = suit[0].toUpperCase();

    // Deck of Cards API URL
    String imageUrl = 'https://deckofcardsapi.com/static/img/$code$shortSuit.png';

    await db.insert('cards', {
      'name': '$code of $suit',
      'suit': suit,
      'imageUrl': imageUrl,
      'folderId': suits.indexOf(suit) + 1,
    });
  }
}

   
  }

  // CRUD methods for folders
  Future<List<Map<String, dynamic>>> getFolders() async {
    final db = await database;
    return db.query('folders');
  }

  // CRUD methods for cards
  Future<List<Map<String, dynamic>>> getCards(int folderId) async {
    final db = await database;
    return db.query('cards', where: 'folderId = ?', whereArgs: [folderId]);
  }

  Future<int> insertCard(Map<String, dynamic> card) async {
    final db = await database;
    return db.insert('cards', card);
  }

  Future<int> updateCard(int id, Map<String, dynamic> card) async {
    final db = await database;
    return db.update('cards', card, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteCard(int id) async {
    final db = await database;
    return db.delete('cards', where: 'id = ?', whereArgs: [id]);
  }
}

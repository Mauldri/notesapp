import 'package:noteds_app_5sia3/models/note_model.dart';
import 'package:noteds_app_5sia3/models/user_model.dart'; // This import is unused in the current context but kept for consistency
import 'package:noteds_app_5sia3/models/profile_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  // singleton instance
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  // configuration variables
  static Database? _database;
  final String databaseName = 'notes_app.db';
  final int databaseVersion = 2; // Simplified versioning, as profile is the main addition after v1

  // create user table
  final String createUserTable = '''
    CREATE TABLE users(
    userId INTEGER PRIMARY KEY AUTOINCREMENT,
    userName TEXT UNIQUE NOT NULL,
    userPassword TEXT NOT NULL
    )
    ''';

  // create note table
  final String createNoteTable = '''
    CREATE TABLE notes(
      noteId INTEGER PRIMARY KEY AUTOINCREMENT,
      noteTitle TEXT NOT NULL,
      noteContent TEXT NOT NULL,
      createdAt TEXT DEFAULT CURRENT_TIMESTAMP
    )
  ''';

  // create profile table
  final String createProfileTable = '''
    CREATE TABLE IF NOT EXISTS profil(
      profileId INTEGER PRIMARY KEY AUTOINCREMENT,
      nama TEXT NOT NULL,
      hobi TEXT NOT NULL,
      tanggalLahir TEXT NOT NULL,
      fotoProfil TEXT NOT NULL,
      createdAt TEXT DEFAULT CURRENT_TIMESTAMP,
      updatedAt TEXT DEFAULT CURRENT_TIMESTAMP
    )
  ''';

  // initialize the database
  Future<Database> initDB() async {
    try {
      final databasePath = await getDatabasesPath();
      final path = join(databasePath, databaseName);

      return await openDatabase(
        path,
        version: databaseVersion,
        onCreate: (db, version) async {
          try {
            await db.execute(createUserTable);
            await db.execute(createNoteTable);
            await db.execute(createProfileTable);
            print('Database tables created successfully');
          } catch (e) {
            print('Error creating tables: $e');
            rethrow;
          }
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          try {
            // Migration logic: if upgrading from a version before 2, add the profil table.
            if (oldVersion < 2) {
              await db.execute(createProfileTable);
              print('Profile table added in upgrade from version $oldVersion to $newVersion');
            }
          } catch (e) {
            print('Error upgrading database: $e');
            rethrow;
          }
        },
        onOpen: (db) async {
          print('Database opened successfully');
        },
      );
    } catch (e) {
      print('Error initializing database: $e');
      rethrow;
    }
  }

  // get the database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  // Login method
  Future<bool> login(UserModel user) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'userName = ? AND userPassword = ?',
      whereArgs: [user.userName, user.userPassword],
    );
    return result.isNotEmpty;
  }

  //Fungsi Create Account
  Future<int> createAccount(UserModel user) async {
    final Database db = await database;
    return db.insert('users', user.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Create note method
  Future<int> createNote(NoteModel note) async {
    final Database db = await database;
    return db.insert('notes', note.toMap());
  }

// Get notes method
  Future<List<NoteModel>> getNotes() async {
    final db = await database;
    final result = await db.query('notes', orderBy: 'createdAt DESC');
    return result.map((e) => NoteModel.fromMap(e)).toList();
  }

// Update note method
  Future<int> updateNote(String title, String content, int noteId) async {
    final Database db = await database;
    return db.update(
      'notes',
      {
        'noteTitle': title,
        'noteContent': content,
        'createdAt': DateTime.now().toIso8601String(), // Update timestamp on edit
      },
      where: 'noteId = ?',
      whereArgs: [noteId],
    );
  }

  // Delete notes method
  Future<int> deleteNote(int id) async {
    final Database db = await database;
    return db.delete(
      'notes',
      where: 'noteId = ?',
      whereArgs: [id],
    );
  }

  // Search notes method
  Future<List<NoteModel>> searchNotes(String keyword) async {
    final db = await database;
    final result = await db.query(
      'notes',
      where: 'noteTitle LIKE ? OR noteContent LIKE ?',
      whereArgs: ['%$keyword%', '%$keyword%'],
    );
    return result.map((e) => NoteModel.fromMap(e)).toList();
  }

  // Profile CRUD methods

  // Get profile (assuming single profile for now)
  Future<ProfileModel?> getProfile() async {
    try {
      final db = await database;
      final result = await db.query('profil', limit: 1);
      
      if (result.isNotEmpty) {
        final profileData = result.first;
        print('Profile found: ${profileData['nama'] ?? 'Unknown'}');
        return ProfileModel.fromMap(profileData);
      }
      print('No profile found');
      return null;
    } catch (e) {
      print('Error getting profile: $e');
      rethrow;
    }
  }

  // Delete profile
  Future<int> deleteProfile(int profileId) async {
    try {
      final db = await database;
      final result = await db.delete(
        'profil',
        where: 'profileId = ?',
        whereArgs: [profileId],
      );
      print('Profile deleted: $result rows affected');
      return result;
    } catch (e) {
      print('Error deleting profile: $e');
      rethrow;
    }
  }

  // Save or update profile (upsert)
  Future<int> saveProfile(ProfileModel profile) async {
    final db = await database;
    try {
      final existingProfile = await getProfile();
      
      if (existingProfile != null) {
        // Update existing profile
        print('Updating existing profile with ID: ${existingProfile.profileId}');
        final updatedProfile = profile.copyWith(
          profileId: existingProfile.profileId, // Ensure we use the existing ID
          createdAt: existingProfile.createdAt, // Preserve original creation date
          updatedAt: DateTime.now().toIso8601String(), // Set new update date
        );
        return await db.update('profil', updatedProfile.toMap(), where: 'profileId = ?', whereArgs: [existingProfile.profileId]);
      } else {
        // Insert new profile
        print('Creating new profile');
        final newProfile = profile.copyWith(
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
        );
        return await db.insert('profil', newProfile.toMapForInsert());
      }
    } catch (e) {
      print('Error saving profile: $e');
      rethrow;
    }
  }

  // Reset database (for debugging)
  Future<void> resetDatabase() async {
    try {
      final db = await database;
      await db.delete('profil');
      print('Database reset successfully');
    } catch (e) {
      print('Error resetting database: $e');
      rethrow;
    }
  }

  // Check if profil table exists
  Future<bool> isProfilTableExists() async {
    try {
      final db = await database;
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='profil'"
      );
      return result.isNotEmpty;
    } catch (e) {
      print('Error checking profil table existence: $e');
      return false;
    }
  }
}

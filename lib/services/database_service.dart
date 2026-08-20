import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static final DatabaseService instance =
      DatabaseService._internal();

  static Database? _database;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();

    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(
      databasePath,
      'med_reminder.db',
    );

    return await openDatabase(
      path,

      // Mudamos de versão 1 para versão 2.
      version: 2,

      // Executado quando o banco é criado pela primeira vez.
      onCreate: _createDatabase,

      // Executado quando existe um banco antigo.
      onUpgrade: _upgradeDatabase,
    );
  }

  // ============================================================
  // CRIAÇÃO DO BANCO
  // ============================================================

  Future<void> _createDatabase(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE medications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dosageAmount REAL NOT NULL,
        dosageUnit TEXT NOT NULL,
        times TEXT NOT NULL
      )
    ''');
  }

  // ============================================================
  // ATUALIZAÇÃO DO BANCO
  // ============================================================

  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Banco antigo: versão 1
    if (oldVersion < 2) {
      // Guarda os medicamentos antigos.
      final oldMedications = await db.query(
        'medications',
      );

      // Cria a nova tabela.
      await db.execute('''
        CREATE TABLE medications_new (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          dosageAmount REAL NOT NULL,
          dosageUnit TEXT NOT NULL,
          times TEXT NOT NULL
        )
      ''');

      // Transfere os dados antigos para a nova estrutura.
      for (final medication in oldMedications) {
        final oldDosage =
            medication['dosage']?.toString() ?? '';

        double dosageAmount = 0;
        String dosageUnit = 'mg';

        // Exemplo:
        // "500 mg"
        // vira:
        // dosageAmount = 500
        // dosageUnit = "mg"

        final parts =
            oldDosage.trim().split(RegExp(r'\s+'));

        if (parts.isNotEmpty) {
          dosageAmount =
              double.tryParse(
                    parts[0].replaceAll(',', '.'),
                  ) ??
                  0;
        }

        if (parts.length > 1) {
          dosageUnit = parts[1];
        }

        await db.insert(
          'medications_new',
          {
            'id': medication['id'],
            'name': medication['name'],
            'dosageAmount': dosageAmount,
            'dosageUnit': dosageUnit,
            'times': medication['times'],
          },
        );
      }

      // Remove a tabela antiga.
      await db.execute('''
        DROP TABLE medications
      ''');

      // Renomeia a tabela nova.
      await db.execute('''
        ALTER TABLE medications_new
        RENAME TO medications
      ''');
    }
  }
}
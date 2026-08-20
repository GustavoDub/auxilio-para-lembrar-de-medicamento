import '../models/medication.dart';
import '../services/database_service.dart';

class MedicationRepository {
  final DatabaseService databaseService;

  MedicationRepository({
    DatabaseService? databaseService,
  }) : databaseService =
            databaseService ?? DatabaseService.instance;

  // ADICIONAR
  Future<int> addMedication(
    Medication medication,
  ) async {
    final db = await databaseService.database;

    return await db.insert(
      'medications',
      medication.toMap(),
    );
  }

  // BUSCAR TODOS
  Future<List<Medication>> getMedications() async {
    final db = await databaseService.database;

    final List<Map<String, dynamic>> maps =
        await db.query(
      'medications',
      orderBy: 'id ASC',
    );

    return maps
        .map(
          (map) => Medication.fromMap(map),
        )
        .toList();
  }

  // EXCLUIR
  Future<int> deleteMedication(
    int id,
  ) async {
    final db = await databaseService.database;

    return await db.delete(
      'medications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ATUALIZAR
  Future<int> updateMedication(
    Medication medication,
  ) async {
    final db = await databaseService.database;

    return await db.update(
      'medications',
      medication.toMap(),
      where: 'id = ?',
      whereArgs: [medication.id],
    );
  }
}
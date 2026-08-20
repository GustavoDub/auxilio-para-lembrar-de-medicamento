import 'package:flutter/material.dart';

import '../models/medication.dart';
import '../repositories/medication_repository.dart';
import '../services/notification_service.dart';
import 'add_medication_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
  });

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MedicationRepository repository =
      MedicationRepository();

  List<Medication> medications = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    loadMedications();
  }

  // ============================================================
  // CARREGAR MEDICAMENTOS
  // ============================================================

  Future<void> loadMedications() async {
    final loadedMedications =
        await repository.getMedications();

    if (!mounted) {
      return;
    }

    setState(() {
      medications = loadedMedications;
      isLoading = false;
    });
  }

  // ============================================================
  // GERAR ID DA NOTIFICAÇÃO
  // ============================================================

  int notificationId(
    int medicationId,
    int timeIndex,
  ) {
    return (medicationId * 100) + timeIndex;
  }

  // ============================================================
  // AGENDAR NOTIFICAÇÕES
  // ============================================================

  Future<void> scheduleMedicationNotifications(
    Medication medication,
  ) async {
    if (medication.id == null) {
      return;
    }

    for (
      int index = 0;
      index < medication.times.length;
      index++
    ) {
      final time =
          medication.times[index];

      final id = notificationId(
        medication.id!,
        index,
      );

      await NotificationService.instance
          .scheduleMedication(
        notificationId: id,
        medicationName: medication.name,
        dosage:
            '${medication.dosageAmount} ${medication.dosageUnit}',
        hour: time.hour,
        minute: time.minute,
      );
    }
  }

  // ============================================================
  // CANCELAR NOTIFICAÇÕES DO MEDICAMENTO
  // ============================================================

  Future<void> cancelMedicationNotifications(
    Medication medication,
  ) async {
    if (medication.id == null) {
      return;
    }

    for (
      int index = 0;
      index < medication.times.length;
      index++
    ) {
      final id = notificationId(
        medication.id!,
        index,
      );

      await NotificationService.instance
          .cancelNotification(id);
    }
  }

  // ============================================================
  // ADICIONAR MEDICAMENTO
  // ============================================================

  Future<void> addMedication() async {
    final Medication? medication =
        await Navigator.push<Medication>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const AddMedicationScreen(),
      ),
    );

    if (medication == null) {
      return;
    }

    // Primeiro salva no SQLite.
    final int id =
        await repository.addMedication(
      medication,
    );

    // Cria uma versão do medicamento
    // contendo o ID gerado pelo banco.
    final Medication medicationWithId =
        Medication(
      id: id,
      name: medication.name,
      dosageAmount:
          medication.dosageAmount,
      dosageUnit:
          medication.dosageUnit,
      times: medication.times,
    );

    // Agenda os horários.
    await scheduleMedicationNotifications(
      medicationWithId,
    );

    await loadMedications();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          '💊 Medicamento salvo e horários agendados!',
        ),
      ),
    );
  }

  // ============================================================
  // EDITAR MEDICAMENTO
  // ============================================================

  Future<void> editMedication(
    Medication medication,
  ) async {
    final Medication? updatedMedication =
        await Navigator.push<Medication>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddMedicationScreen(
          medication: medication,
        ),
      ),
    );

    if (updatedMedication == null) {
      return;
    }

    // Cancela os horários antigos.
    await cancelMedicationNotifications(
      medication,
    );

    // Atualiza o banco.
    await repository.updateMedication(
      updatedMedication,
    );

    // Agenda os novos horários.
    await scheduleMedicationNotifications(
      updatedMedication,
    );

    await loadMedications();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          '💊 Medicamento atualizado e horários reagendados!',
        ),
      ),
    );
  }

  // ============================================================
  // EXCLUIR MEDICAMENTO
  // ============================================================

  Future<void> deleteMedication(
    int index,
  ) async {
    final medication =
        medications[index];

    if (medication.id == null) {
      return;
    }

    final bool? confirmed =
        await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Excluir medicamento?',
          ),

          content: Text(
            'Deseja realmente excluir '
            '${medication.name}?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },

              child: const Text(
                'Cancelar',
              ),
            ),

            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },

              child: const Text(
                'Excluir',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    // Cancela os alarmes primeiro.
    await cancelMedicationNotifications(
      medication,
    );

    // Depois remove do banco.
    await repository.deleteMedication(
      medication.id!,
    );

    await loadMedications();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Medicamento excluído e alarmes cancelados.',
        ),
      ),
    );
  }

  // ============================================================
  // FORMATAR HORÁRIOS
  // ============================================================

  String formatTimes(
    BuildContext context,
    List<TimeOfDay> times,
  ) {
    return times
        .map(
          (time) =>
              time.format(context),
        )
        .join(' • ');
  }

  // ============================================================
  // INTERFACE
  // ============================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MedReminder',
        ),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : medications.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhum medicamento cadastrado.',
                    style: TextStyle(
                      fontSize: 20,
                    ),
                    textAlign:
                        TextAlign.center,
                  ),
                )
              : ListView.builder(
                  itemCount:
                      medications.length,

                  itemBuilder:
                      (
                    context,
                    index,
                  ) {
                    final medication =
                        medications[index];

                    return Card(
                      margin:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),

                      child: ListTile(
                        leading:
                            const Icon(
                          Icons.medication,
                          size: 32,
                        ),

                        title: Text(
                          medication.name,
                        ),

                        subtitle: Text(
                          '${medication.dosageAmount} '
                          '${medication.dosageUnit}\n'
                          '${formatTimes(
                            context,
                            medication.times,
                          )}',
                        ),

                        trailing:
                            Row(
                          mainAxisSize:
                              MainAxisSize.min,

                          children: [
                            IconButton(
                              icon:
                                  const Icon(
                                Icons.edit,
                              ),

                              onPressed: () {
                                editMedication(
                                  medication,
                                );
                              },
                            ),

                            IconButton(
                              icon:
                                  const Icon(
                                Icons.delete,
                              ),

                              onPressed: () {
                                deleteMedication(
                                  index,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

      floatingActionButton:
          FloatingActionButton(
        onPressed:
            addMedication,

        child:
            const Icon(
          Icons.add,
        ),
      ),
    );
  }
}
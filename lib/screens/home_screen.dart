import 'package:flutter/material.dart';
import '../models/medication.dart';
import 'add_medication_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Medication> medications = [];

  Future<void> addMedication() async {
    final Medication? medication = await Navigator.push<Medication>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddMedicationScreen(),
      ),
    );

    if (medication != null) {
      setState(() {
        medications.add(medication);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MedReminder'),
      ),

      body: medications.isEmpty
          ? const Center(
              child: Text(
                'Nenhum medicamento cadastrado.',
                style: TextStyle(
                  fontSize: 20,
                ),
                textAlign: TextAlign.center,
              ),
            )
          : ListView.builder(
              itemCount: medications.length,

              itemBuilder: (context, index) {
                final medication = medications[index];

                return ListTile(
                  leading: const Icon(
                    Icons.medication,
                  ),

                  title: Text(
                    medication.name,
                  ),

                  subtitle: Text(
                    '${medication.dosage} • '
                    '${medication.time.format(context)} • '
                    '${medication.frequency}x ao dia',
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: addMedication,

        child: const Icon(
          Icons.add,
        ),
      ),
    );
  }
}
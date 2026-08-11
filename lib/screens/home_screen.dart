import 'package:flutter/material.dart';
import 'add_medication_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> medications = [];

  void addMedication() async {
    final medication = await Navigator.push(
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
              ),
            )
          : ListView.builder(
              itemCount: medications.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.medication),
                  title: Text(medications[index]),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: addMedication,
        child: const Icon(Icons.add),
      ),
    );
  }
}
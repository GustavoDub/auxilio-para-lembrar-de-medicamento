import 'package:flutter/material.dart';
import '../models/medication.dart';

class AddMedicationScreen extends StatefulWidget {
  const AddMedicationScreen({super.key});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dosageController = TextEditingController();

  TimeOfDay? selectedTime;

  int selectedFrequency = 1;

  @override
  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    super.dispose();
  }

  Future<void> selectTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  void saveMedication() {
    final name = nameController.text.trim();
    final dosage = dosageController.text.trim();

    if (name.isEmpty || dosage.isEmpty || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha todos os campos.'),
        ),
      );

      return;
    }

    final medication = Medication(
      name: name,
      dosage: dosage,
      time: selectedTime!,
      frequency: selectedFrequency,
    );

    Navigator.pop(context, medication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adicionar medicamento'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nome do medicamento',
                hintText: 'Ex.: Paracetamol',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: dosageController,
              decoration: const InputDecoration(
                labelText: 'Dosagem',
                hintText: 'Ex.: 500 mg',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            ListTile(
              leading: const Icon(Icons.access_time),

              title: const Text('Horário'),

              subtitle: Text(
                selectedTime == null
                    ? 'Nenhum horário selecionado'
                    : selectedTime!.format(context),
              ),

              trailing: const Icon(Icons.edit),

              onTap: selectTime,
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField<int>(
              value: selectedFrequency,

              decoration: const InputDecoration(
                labelText: 'Frequência',
                border: OutlineInputBorder(),
              ),

              items: const [
                DropdownMenuItem(
                  value: 1,
                  child: Text('1 vez ao dia'),
                ),

                DropdownMenuItem(
                  value: 2,
                  child: Text('2 vezes ao dia'),
                ),

                DropdownMenuItem(
                  value: 3,
                  child: Text('3 vezes ao dia'),
                ),

                DropdownMenuItem(
                  value: 4,
                  child: Text('4 vezes ao dia'),
                ),
              ],

              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedFrequency = value;
                  });
                }
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: saveMedication,

                child: const Text('Salvar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
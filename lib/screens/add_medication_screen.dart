import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/medication.dart';

class AddMedicationScreen extends StatefulWidget {
  final Medication? medication;

  const AddMedicationScreen({
    super.key,
    this.medication,
  });

  @override
  State<AddMedicationScreen> createState() =>
      _AddMedicationScreenState();
}

class _AddMedicationScreenState
    extends State<AddMedicationScreen> {
  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController dosageController =
      TextEditingController();

  final List<TimeOfDay> selectedTimes = [];

  // Unidades disponíveis para a dosagem.
  final List<String> dosageUnits = [
    'mg',
    'g',
    'mcg',
    'mL',
  ];

  String selectedDosageUnit = 'mg';

  @override
  void initState() {
    super.initState();

    final medication = widget.medication;

    // Se estamos editando um medicamento,
    // preenche os campos com os dados existentes.
    if (medication != null) {
      nameController.text = medication.name;

      dosageController.text =
          medication.dosageAmount % 1 == 0
              ? medication.dosageAmount.toStringAsFixed(0)
              : medication.dosageAmount.toString();

      selectedDosageUnit =
          medication.dosageUnit;

      selectedTimes.addAll(
        medication.times,
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    dosageController.dispose();

    super.dispose();
  }

  // ============================================================
  // ADICIONAR HORÁRIO
  // ============================================================

  Future<void> selectTime() async {
    final TimeOfDay? pickedTime =
        await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime == null) {
      return;
    }

    // Verifica se o horário já foi adicionado.
    final bool alreadyExists =
        selectedTimes.any(
      (time) =>
          time.hour == pickedTime.hour &&
          time.minute == pickedTime.minute,
    );

    if (alreadyExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Esse horário já foi adicionado.',
          ),
        ),
      );

      return;
    }

    setState(() {
      selectedTimes.add(pickedTime);

      // Mantém os horários em ordem.
      selectedTimes.sort(
        (a, b) {
          final int minutesA =
              a.hour * 60 + a.minute;

          final int minutesB =
              b.hour * 60 + b.minute;

          return minutesA.compareTo(
            minutesB,
          );
        },
      );
    });
  }

  // ============================================================
  // REMOVER HORÁRIO
  // ============================================================

  void removeTime(int index) {
    setState(() {
      selectedTimes.removeAt(index);
    });
  }

  // ============================================================
  // SALVAR MEDICAMENTO
  // ============================================================

  void saveMedication() {
    final String name =
        nameController.text.trim();

    final String dosageText =
        dosageController.text.trim();

    // Verifica o nome.
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Digite o nome do medicamento.',
          ),
        ),
      );

      return;
    }

    // Verifica a dosagem.
    if (dosageText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Digite a dosagem.',
          ),
        ),
      );

      return;
    }

    // Converte a dosagem para número.
    final double? dosageAmount =
        double.tryParse(
      dosageText.replaceAll(',', '.'),
    );

    // Verifica se a dosagem é válida.
    if (dosageAmount == null ||
        dosageAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Digite uma dosagem válida.',
          ),
        ),
      );

      return;
    }

    // Verifica se existe pelo menos um horário.
    if (selectedTimes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Adicione pelo menos um horário.',
          ),
        ),
      );

      return;
    }

    // Cria o objeto Medication.
    final Medication medication =
        Medication(
      id: widget.medication?.id,
      name: name,
      dosageAmount: dosageAmount,
      dosageUnit: selectedDosageUnit,
      times: selectedTimes,
    );

    // Retorna o medicamento para a HomeScreen.
    Navigator.pop(
      context,
      medication,
    );
  }

  // ============================================================
  // INTERFACE
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final bool isEditing =
        widget.medication != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing
              ? 'Editar medicamento'
              : 'Adicionar medicamento',
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,

          children: [
            // ==================================================
            // NOME DO MEDICAMENTO
            // ==================================================

            TextField(
              controller: nameController,

              keyboardType:
                  TextInputType.text,

              // Permite letras, acentos,
              // espaços e hífen.
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(
                    r'[A-Za-zÀ-ÖØ-öø-ÿ\s-]',
                  ),
                ),
              ],

              decoration: const InputDecoration(
                labelText:
                    'Nome do medicamento',

                hintText:
                    'Ex.: Paracetamol',

                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // ==================================================
            // DOSAGEM
            // ==================================================

            const Text(
              'Dosagem',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                // ==============================================
                // QUANTIDADE
                // ==============================================

                Expanded(
                  child: TextField(
                    controller:
                        dosageController,

                    keyboardType:
                        const TextInputType
                            .numberWithOptions(
                      decimal: true,
                    ),

                    // Permite somente números,
                    // ponto e vírgula.
                    inputFormatters: [
                      FilteringTextInputFormatter
                          .allow(
                        RegExp(
                          r'[\d,.]',
                        ),
                      ),
                    ],

                    decoration:
                        const InputDecoration(
                      labelText:
                          'Quantidade',

                      hintText:
                          'Ex.: 500',

                      border:
                          OutlineInputBorder(),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // ==============================================
                // UNIDADE
                // ==============================================

                Expanded(
                  child:
                      DropdownButtonFormField<
                          String>(
                    initialValue:
                        selectedDosageUnit,

                    decoration:
                        const InputDecoration(
                      labelText:
                          'Unidade',

                      border:
                          OutlineInputBorder(),
                    ),

                    items: dosageUnits
                        .map(
                          (unit) =>
                              DropdownMenuItem<
                                  String>(
                            value: unit,

                            child:
                                Text(unit),
                          ),
                        )
                        .toList(),

                    onChanged:
                        (value) {
                      if (value == null) {
                        return;
                      }

                      setState(() {
                        selectedDosageUnit =
                            value;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // ==================================================
            // HORÁRIOS
            // ==================================================

            const Text(
              'Horários',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            if (selectedTimes.isEmpty)
              const Text(
                'Nenhum horário adicionado.',
              ),

            if (selectedTimes.isNotEmpty)
              ListView.builder(
                shrinkWrap: true,

                physics:
                    const NeverScrollableScrollPhysics(),

                itemCount:
                    selectedTimes.length,

                itemBuilder: (
                  context,
                  index,
                ) {
                  final TimeOfDay time =
                      selectedTimes[index];

                  return ListTile(
                    contentPadding:
                        EdgeInsets.zero,

                    leading:
                        const Icon(
                      Icons.access_time,
                    ),

                    title: Text(
                      time.format(
                        context,
                      ),
                    ),

                    trailing:
                        IconButton(
                      icon:
                          const Icon(
                        Icons.delete,
                      ),

                      onPressed: () {
                        removeTime(
                          index,
                        );
                      },
                    ),
                  );
                },
              ),

            const SizedBox(height: 10),

            // ==================================================
            // BOTÃO ADICIONAR HORÁRIO
            // ==================================================

            OutlinedButton.icon(
              onPressed: selectTime,

              icon:
                  const Icon(
                Icons.add_alarm,
              ),

              label:
                  const Text(
                'Adicionar horário',
              ),
            ),

            const SizedBox(height: 30),

            // ==================================================
            // BOTÃO SALVAR
            // ==================================================

            SizedBox(
              width: double.infinity,

              child:
                  ElevatedButton(
                onPressed:
                    saveMedication,

                child: Text(
                  isEditing
                      ? 'Salvar alterações'
                      : 'Salvar medicamento',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MedReminderApp());
}

class MedReminderApp extends StatelessWidget {
  const MedReminderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MedReminder',

      home: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: const Text("MedReminder"),
              centerTitle: true,
            ),

            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.medication,
                      size: 100,
                      color: Colors.blue,
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Nunca mais esqueça seus medicamentos.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 40),

                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomeScreen(),
                          ),
                        );
                      },
                      child: const Text("Começar"),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
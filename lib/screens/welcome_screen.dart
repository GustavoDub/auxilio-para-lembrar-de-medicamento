import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import 'home_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
  });

  Future<void> testNotification() async {
    await NotificationService.instance
        .showTestNotification();
  }

  Future<void> testAlarmInOneMinute() async {
    await NotificationService.instance
        .scheduleTestInOneMinute();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MedReminder',
        ),
        centerTitle: true,
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,

            children: [
              const Icon(
                Icons.medication,
                size: 100,
                color: Colors.blue,
              ),

              const SizedBox(height: 20),

              const Text(
                'Nunca mais esqueça seus medicamentos.',
                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 40),

              // ==================================================
              // BOTÃO PRINCIPAL
              // ==================================================

              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (context) =>
                          const HomeScreen(),
                    ),
                  );
                },

                child: const Text(
                  'Começar',
                ),
              ),

              const SizedBox(height: 20),

              // ==================================================
              // TESTE DE NOTIFICAÇÃO IMEDIATA
              // ==================================================

              OutlinedButton.icon(
                onPressed: () async {
                  await testNotification();
                },

                icon: const Icon(
                  Icons.notifications,
                ),

                label: const Text(
                  'Testar notificação',
                ),
              ),

              const SizedBox(height: 12),

              // ==================================================
              // TESTE DE ALARME EM 1 MINUTO
              // ==================================================

              OutlinedButton.icon(
                onPressed: () async {
                  await testAlarmInOneMinute();

                  if (!context.mounted) {
                    return;
                  }

                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        '🔔 Alarme agendado para 1 minuto!',
                      ),
                    ),
                  );
                },

                icon: const Icon(
                  Icons.alarm,
                ),

                label: const Text(
                  'Testar alarme em 1 minuto',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
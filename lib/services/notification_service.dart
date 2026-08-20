import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService instance =
      NotificationService._internal();

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin notifications =
      FlutterLocalNotificationsPlugin();

  // ============================================================
  // INICIALIZAÇÃO
  // ============================================================

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const InitializationSettings settings =
        InitializationSettings(
      android: androidSettings,
    );

    await notifications.initialize(settings);

    final android =
        notifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

    // Permissão para notificações.
    await android?.requestNotificationsPermission();

    // Permissão para alarmes exatos.
    await android?.requestExactAlarmsPermission();
  }

  // ============================================================
  // NOTIFICAÇÃO IMEDIATA
  // ============================================================

  Future<void> showTestNotification() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'med_reminder_channel',
      'Lembretes de medicamentos',
      channelDescription:
          'Notificações dos horários dos medicamentos',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const NotificationDetails details =
        NotificationDetails(
      android: androidDetails,
    );

    await notifications.show(
      1,
      '💊 MedReminder',
      'Hora de tomar seu medicamento!',
      details,
    );

    print('NOTIFICAÇÃO IMEDIATA ENVIADA');
  }

  // ============================================================
  // TESTE DE ALARME EM 1 MINUTO
  // ============================================================

  Future<void> scheduleTestInOneMinute() async {
    final tz.TZDateTime now =
        tz.TZDateTime.now(tz.local);

    final tz.TZDateTime scheduledDate =
        now.add(
      const Duration(minutes: 1),
    );

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'med_reminder_test_channel',
      'Teste de alarme',
      channelDescription:
          'Canal usado para testar alarmes do MedReminder',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const NotificationDetails details =
        NotificationDetails(
      android: androidDetails,
    );

    // Cancela teste anterior.
    await notifications.cancel(999999);

    await notifications.zonedSchedule(
      999999,
      '🔔 TESTE DO MEDREMINDER',
      'O alarme de 1 minuto funcionou!',
      scheduledDate,
      details,
      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle,
    );

    print('');
    print('========================================');
    print('TESTE DE ALARME AGENDADO');
    print('Agora LOCAL: $now');
    print('Disparo LOCAL: $scheduledDate');
    print('ID: 999999');
    print('========================================');
    print('');

    await showPendingNotifications();
  }

  // ============================================================
  // AGENDAR MEDICAMENTO
  // ============================================================

  Future<void> scheduleMedication({
    required int notificationId,
    required String medicationName,
    required String dosage,
    required int hour,
    required int minute,
  }) async {
    final tz.TZDateTime now =
        tz.TZDateTime.now(tz.local);

    // Cria o horário escolhido pelo usuário
    // usando o timezone local.
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // Se o horário já passou hoje,
    // agenda para amanhã.
    if (scheduledDate.isBefore(now)) {
      scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + 1,
        hour,
        minute,
      );
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'med_reminder_channel',
      'Lembretes dos medicamentos',
      channelDescription:
          'Notificações dos horários dos medicamentos',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const NotificationDetails details =
        NotificationDetails(
      android: androidDetails,
    );

    // ==========================================================
    // AGENDAMENTO
    // ==========================================================
    //
    // IMPORTANTE:
    // Por enquanto NÃO usamos:
    //
    // matchDateTimeComponents:
    //     DateTimeComponents.time
    //
    // Assim conseguimos testar primeiro
    // um disparo único.
    //

    await notifications.zonedSchedule(
      notificationId,
      '💊 Hora do medicamento',
      '$medicationName — $dosage',
      scheduledDate,
      details,
      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle,
    );

    // ==========================================================
    // LOG
    // ==========================================================

    print('');
    print('========================================');
    print('MEDICAMENTO AGENDADO');
    print('Agora LOCAL: $now');

    print(
      'Agora LOCAL formatado: '
      '${now.hour}:'
      '${now.minute.toString().padLeft(2, '0')}',
    );

    print(
      'Horário escolhido: '
      '$hour:'
      '${minute.toString().padLeft(2, '0')}',
    );

    print('Disparo LOCAL: $scheduledDate');

    print(
      'Disparo formatado: '
      '${scheduledDate.day}/'
      '${scheduledDate.month}/'
      '${scheduledDate.year} '
      '${scheduledDate.hour}:'
      '${scheduledDate.minute.toString().padLeft(2, '0')}',
    );

    print('ID: $notificationId');
    print('Medicamento: $medicationName');
    print('Dosagem: $dosage');
    print('========================================');
    print('');

    await showPendingNotifications();
  }

  // ============================================================
  // CANCELAR UMA NOTIFICAÇÃO
  // ============================================================

  Future<void> cancelNotification(
    int notificationId,
  ) async {
    await notifications.cancel(
      notificationId,
    );

    print(
      'Notificação cancelada: $notificationId',
    );
  }

  // ============================================================
  // CANCELAR TODAS
  // ============================================================

  Future<void> cancelAllNotifications() async {
    await notifications.cancelAll();

    print(
      'Todas as notificações foram canceladas.',
    );
  }

  // ============================================================
  // MOSTRAR NOTIFICAÇÕES PENDENTES
  // ============================================================

  Future<void> showPendingNotifications() async {
    final pending =
        await notifications.pendingNotificationRequests();

    print('');
    print('========================================');
    print('NOTIFICAÇÕES PENDENTES');
    print(
      'Quantidade: ${pending.length}',
    );
    print('========================================');

    if (pending.isEmpty) {
      print(
        'Nenhuma notificação está agendada.',
      );
    }

    for (final notification in pending) {
      print(
        'ID: ${notification.id}',
      );

      print(
        'Título: ${notification.title}',
      );

      print(
        'Mensagem: ${notification.body}',
      );

      print(
        '----------------------------------------',
      );
    }

    print('========================================');
    print('');
  }
}
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';

import 'src/call/call_event_channel.dart';
import 'src/call/customer_directory.dart';
import 'src/call/incoming_call_controller.dart';
import 'src/call/incoming_call_use_case.dart';
import 'src/config/tenant_config_repository.dart';
import 'src/data/local/app_database.dart';
import 'src/logging/call_log_repository.dart';
import 'src/notification/console_notification_service.dart';
import 'src/notification/local_notification_service.dart';
import 'src/notification/notification_service.dart';
import 'src/ui/candidate_list_screen.dart';

const _defaultTenantId = String.fromEnvironment('TENANT_ID', defaultValue: '');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CallScreeningApp());
}

class CallScreeningApp extends StatelessWidget {
  const CallScreeningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const _AppBootstrap(),
      routes: {
        '/candidates': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments as List<String>? ??
              const <String>[];
          return CandidateListScreen(names: args);
        },
      },
    );
  }
}

class _AppBootstrap extends StatefulWidget {
  const _AppBootstrap();

  @override
  State<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<_AppBootstrap> {
  StreamSubscription<String>? _incomingSubscription;

  @override
  void initState() {
    super.initState();
    _startIncomingCallBridge();
  }

  Future<void> _startIncomingCallBridge() async {
    final database = AppDatabase();
    final tenantRepository = TenantConfigRepository(database: database);
    final savedTenantId = await tenantRepository.getTenantId();
    if ((savedTenantId == null || savedTenantId.isEmpty) &&
        _defaultTenantId.isNotEmpty) {
      await tenantRepository.saveTenantId(_defaultTenantId);
    }

    final NotificationService notificationService =
        Platform.isAndroid
            ? await LocalNotificationService.create()
            : ConsoleNotificationService();
    final logRepository = CallLogRepository();
    final controller = IncomingCallController(
      notificationService: notificationService,
      callLogRepository: logRepository,
    );
    final useCase = IncomingCallUseCase(
      tenantConfigRepository: tenantRepository,
      customerDirectory: EmptyCustomerDirectory(),
      incomingCallController: controller,
    );

    _incomingSubscription = CallEventChannel().incomingCalls().listen(
      useCase.processIncomingNumber,
    );
  }

  @override
  void dispose() {
    _incomingSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Call Screening Setup')));
  }
}

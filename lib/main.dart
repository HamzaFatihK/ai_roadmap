import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'features/roadmap/presentation/pages/main_screen.dart';
import 'features/roadmap/data/datasources/local_database_service.dart'; 
// BİLDİRİM SERVİSİ İMPORTU EKLENDİ
import 'features/roadmap/data/datasources/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR', null);

  // Veritabanını başlat
  try {
    await LocalDatabaseService.initializeDB();
  } catch (e) {
    debugPrint("DB Hatası: $e");
  }

  // Bildirim servisini sadece başlat (İzin istemeyi sonraya bırak)
  final notificationService = NotificationService();
  await notificationService.init();

  runApp(const AiRoadmapApp());
}

class AiRoadmapApp extends StatelessWidget {
  const AiRoadmapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ai Roadmap',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const MainScreen(),
    );
  }
}
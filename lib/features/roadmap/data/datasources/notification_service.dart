import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  // --- SINGLETON MANTIĞI ---
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

 Future<void> init() async {
    tz.initializeTimeZones();
    // Konum ayarını bir try-catch içine alalım, bazen burada kilitlenebiliyor
    try {
      tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    } catch (e) {
      debugPrint("Zaman dilimi ayarlanırken hata: $e");
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        debugPrint('Bildirime tıklandı');
      },
    );
  }

 Future<void> requestPermissions() async {
    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      
      await androidImplementation?.requestNotificationsPermission();
    }
  }

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'task_reminders_final', // ID'yi tekrar değiştirdik ki Android sıfır kanal sansın
        'Görev Hatırlatıcıları', 
        channelDescription: 'Görevlerden önce bildirim gönderir',
        importance: Importance.max, 
        priority: Priority.high,
        ticker: 'ticker',
        playSound: true,
        enableVibration: true,
        // HATA VEREN SATIR YERİNE BUNU KULLANIYORUZ:
        visibility: NotificationVisibility.public, 
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  /*// --- 🧪 TEST BİLDİRİMİ (Sistemi denemek için) ---
  Future<void> showTestNotification() async {
    await flutterLocalNotificationsPlugin.show(
      id: 0, // Parametrenin adını ekledik
      title: 'Sistem Aktif! 🚀', // Parametrenin adını ekledik
      body: 'Bildirim altyapısı kusursuz çalışıyor.', // Parametrenin adını ekledik
      notificationDetails: _notificationDetails(), // Parametrenin adını ekledik
    );
  }*/

// --- 1. GÖREV HATIRLATICISI (15 Dk Önce) ---
  // --- 1. GÖREV HATIRLATICISI (15 Dk Önce) ---
  Future<void> scheduleTaskReminder({
    required int taskId, 
    required String taskName,
    required DateTime scheduledTime, 
  }) async {
    
    // Asıl mantığımıza geri döndük:
    final reminderTime = scheduledTime.subtract(const Duration(minutes: 15));

    if (reminderTime.isBefore(DateTime.now())) return;

    final tz.TZDateTime tzReminderTime = tz.TZDateTime.from(reminderTime, tz.local);

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: taskId,
        title: 'Odaklanma Zamanı! 🎯',
        body: "Kahveni al, '$taskName' görevine başlamana son 15 dakika kaldı.",
        scheduledDate: tzReminderTime,
        notificationDetails: _notificationDetails(),
        // inexact yerine EXACT kullanıyoruz:
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // Bu modda bırakıyoruz
      );
      debugPrint("🔔 BİLDİRİM KURULDU: '$taskName' için saat $tzReminderTime'da çalacak.");
    } catch (e) {
      debugPrint("❌ Bildirim hatası: $e");
    }
  }
  // --- 2. PLANLAMA HATIRLATICISI (Takip Bildirimi) ---
  Future<void> schedulePlanningReminder() async {
    // Hatırlatıcıyı yarına (veya 1 gün sonrasına) kuruyoruz
    final scheduledDate = tz.TZDateTime.now(tz.local).add(const Duration(days: 1));

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: 999, // Sabit bir ID verdik, çünkü bu genel bir hatırlatma.
      title: 'Planlama Vakti! 🎯',
      body: 'Havuzda bekleyen görevlerin var. Hedeflerine ulaşmak için onları takvimine yerleştirmeyi unutma.',
      scheduledDate: scheduledDate,
      notificationDetails: _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
    
    debugPrint("🔔 BİLDİRİM KURULDU: Takip hatırlatıcısı $scheduledDate için ayarlandı.");
  }

/*
// --- İZOLASYON TESTİ (Zil Butonu İçin) ---
  Future<void> scheduleTestNotification() async {
    // Şu andan tam 1 dakika sonrasını hesapla
    final tz.TZDateTime scheduledTime = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 1));

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: 888, // Sadece bu teste özel bir ID
        title: '🧪 İzolasyon Testi Başarılı!',
        body: 'Eğer bunu görüyorsan, saatli bildirim mekanizması kusursuz çalışıyor demektir.',
        scheduledDate: scheduledTime,
        notificationDetails: _notificationDetails(), // Önceki yazdığımız detayları kullanıyor
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, 
      );
      debugPrint("⏳ TEST KURULDU: 1 dakika sonra ($scheduledTime) bildirim ekrana düşmeli.");
    } catch (e) {
      debugPrint("❌ TEST KURULURKEN HATA: $e");
    }
  }*/

// --- ANLIK BİLDİRİM (Yapay Zeka İçin) ---
  Future<void> showPlanReadyNotification(String goalTitle) async {
    try {
      await flutterLocalNotificationsPlugin.show(
        id: 777, // Bu bildirim için sabit bir ID (çakışmaması için)
        title: 'Planın Hazır! 🚀',
        body: "'$goalTitle' hedefin için yol haritanı oluşturdum. Hemen incelemeye başla!",
        notificationDetails: _notificationDetails(), // Aynı yüksek öncelikli ayarlarımızı kullanıyoruz
      );
    } catch (e) {
      debugPrint("❌ Anlık bildirim hatası: $e");
    }
  }

  // --- BİLDİRİM İPTAL ETME (Checkbox'a tıklanınca çağrılacak) ---
  Future<void> cancelNotification(int id) async {
    try {
      // Senin paket sürümünde 'id:' yazmak zorunlu!
      await flutterLocalNotificationsPlugin.cancel(id: id); 
      debugPrint("🗑️ $id ID'li bildirim iptal edildi.");
    } catch (e) {
      debugPrint("❌ Bildirim iptal hatası: $e");
    }
  }

  // --- GÜN SONU HATIRLATICISI (Saat 21:00) ---
  Future<void> scheduleEndOfDayReminder({
    required int taskId, 
    required String taskName,
    required DateTime scheduledDate, 
  }) async {
    
    // Görevin atandığı günün akşamı saat 21:00'ı hedefliyoruz
    final endOfDay = DateTime(
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      21, // Saat 21
      0,  // Dakika 00
    );

    // Eğer saat 21:00 zaten geçmişse (veya görev geçmiş bir güne atandıysa) kurma
    if (endOfDay.isBefore(DateTime.now())) return;

    final tz.TZDateTime tzReminderTime = tz.TZDateTime.from(endOfDay, tz.local);
    
    // Gün sonu bildiriminin ID'si, görev ID'sinin 100.000 fazlası olsun
    final int endOfDayNotificationId = taskId + 100000;

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: endOfDayNotificationId,
        title: 'Günün Özeti 🌙',
        body: "'$taskName' görevini bugün tamamlayabildin mi? Hemen işaretle!",
        scheduledDate: tzReminderTime,
        notificationDetails: _notificationDetails(), // Aynı yüksek öncelik
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, 
      );
      debugPrint("🔔 GÜN SONU BİLDİRİMİ KURULDU: '$taskName' için saat $tzReminderTime");
    } catch (e) {
      debugPrint("❌ Gün sonu bildirim hatası: $e");
    }
  }

// --- 3. HAVUZ HATIRLATICISI (Salı 19:00 Dürtmesi) ---
  Future<void> scheduleWeeklyPoolReminder() async {
    DateTime now = DateTime.now();
    
    // Bir sonraki Salı gününe kaç gün kaldığını hesaplıyoruz
    int daysUntilTuesday = DateTime.tuesday - now.weekday;
    
    // Eğer bugün Salı (ve saat 19:00'u geçmişse) veya Çarşamba/Perşembe ise haftaya Salı'yı hedefle
    if (daysUntilTuesday < 0 || (daysUntilTuesday == 0 && now.hour >= 19)) {
      daysUntilTuesday += 7; 
    }
    
    // Gelecek Salı'nın tarihini bul ve saati 19:00 yap
    DateTime nextTuesday = DateTime(now.year, now.month, now.day).add(Duration(days: daysUntilTuesday));
    DateTime scheduledDate = DateTime(nextTuesday.year, nextTuesday.month, nextTuesday.day, 19, 0);

    final tz.TZDateTime tzScheduledTime = tz.TZDateTime.from(scheduledDate, tz.local);

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: 999, // Havuz boşalırsa kolayca iptal edebilmek için sabit ID (999)
        title: 'Planlama Vakti! 🗓️',
        body: 'Havuzunda bekleyen görevler var. Haftanı planlayıp hedeflerine bir adım daha yaklaşmak ister misin?',
        scheduledDate: tzScheduledTime,
        notificationDetails: _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      debugPrint("🔔 HAVUZ DÜRTMESİ KURULDU: $tzScheduledTime için ayarlandı.");
    } catch (e) {
      debugPrint("❌ Havuz dürtmesi hatası: $e");
    }
  }

// --- 4. HAFTALIK ÖZET (Pazartesi 09:00) ---
  Future<void> scheduleWeeklySummary({required int newTasks, required int rolloverTasks}) async {
    // Eğer kullanıcının hiç görevi yoksa boşuna bildirim atma
    if (newTasks == 0 && rolloverTasks == 0) return; 

    DateTime now = DateTime.now();
    
    // Bir sonraki Pazartesi gününe kaç gün kaldığını hesaplıyoruz
    int daysUntilMonday = DateTime.monday - now.weekday;
    
    // Eğer bugün Pazartesi (ve saat 09:00'u geçmişse) haftaya Pazartesi'yi hedefle
    if (daysUntilMonday < 0 || (daysUntilMonday == 0 && now.hour >= 9)) {
      daysUntilMonday += 7;
    }

    DateTime nextMonday = DateTime(now.year, now.month, now.day).add(Duration(days: daysUntilMonday));
    DateTime scheduledDate = DateTime(nextMonday.year, nextMonday.month, nextMonday.day, 9, 0); // Saat 09:00
    
    final tz.TZDateTime tzScheduledTime = tz.TZDateTime.from(scheduledDate, tz.local);

    // Duruma Göre Dinamik Metin Üretimi
    String bodyText = "";
    if (rolloverTasks > 0 && newTasks > 0) {
      bodyText = "Bu hafta $newTasks hedefin var. Geçen haftadan sarkan $rolloverTasks görevi de bitirerek harika bir başlangıç yap! 🚀";
    } else if (rolloverTasks > 0) {
      bodyText = "Geçen haftadan kalan $rolloverTasks görev seni bekliyor. Onları temizleyip haftaya hafif başla! ✨";
    } else {
      bodyText = "Bu hafta tamamlaman gereken $newTasks harika görev var. Planını yap ve harekete geç! 🎯";
    }

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: 888, // Haftalık özet için sabit ID (kolay iptal için)
        title: 'Haftalık Özet 🌅',
        body: bodyText,
        scheduledDate: tzScheduledTime,
        notificationDetails: _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      debugPrint("🔔 HAFTALIK ÖZET KURULDU: $tzScheduledTime ($newTasks yeni, $rolloverTasks sarkan)");
    } catch (e) {
      debugPrint("❌ Haftalık özet hatası: $e");
    }
  }

// --- 5. GÜNLÜK SABAH ÖZETİ (Saat 09:00) ---
  Future<void> scheduleMorningSummary({required DateTime date, required int taskCount}) async {
    // O güne özel benzersiz bir ID üretiyoruz (Örn: 20260227)
    // Bu sayede aynı güne yeni görev eklediğinde eski bildirimi otomatik günceller
    int dailyId = int.parse("${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}");

    if (taskCount == 0) {
       await cancelNotification(dailyId); // Görev kalmadıysa sabah bildirimini iptal et
       return;
    }

    DateTime morningTime = DateTime(date.year, date.month, date.day, 9, 0);
    
    // Eğer o günün sabah 09:00'u zaten geçmişse kurmaya çalışma
    if (morningTime.isBefore(DateTime.now())) return;

    final tz.TZDateTime tzMorningTime = tz.TZDateTime.from(morningTime, tz.local);

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: dailyId,
        title: 'Günaydın! ☀️',
        body: 'Bugün tamamlaman gereken $taskCount harika görevin var. Başarılar!',
        scheduledDate: tzMorningTime,
        notificationDetails: _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      debugPrint("🔔 SABAH ÖZETİ KURULDU: $tzMorningTime için ($taskCount görev)");
    } catch (e) {
      debugPrint("❌ Sabah özeti hatası: $e");
    }
  }

}


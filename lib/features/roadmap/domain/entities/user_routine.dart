import 'package:isar/isar.dart';

part 'user_routine.g.dart';

@collection
class UserRoutine {
  Id id = Isar.autoIncrement;

  String? title; // Okul, İş, Uyku...
  
  // 1=Pzt, 7=Paz
  int? dayOfWeek; 
  
  // Dakika cinsinden (Örn: 09:00 -> 540)
  int? startTimeInMinutes;
  int? endTimeInMinutes;

  UserRoutine({
    this.title,
    this.dayOfWeek,
    this.startTimeInMinutes,
    this.endTimeInMinutes,
  });

  // UI'da kolay göstermek için yardımcı (Opsiyonel)
  String get timeString {
    if (startTimeInMinutes == null || endTimeInMinutes == null) return "";
    final startH = (startTimeInMinutes! ~/ 60).toString().padLeft(2, '0');
    final startM = (startTimeInMinutes! % 60).toString().padLeft(2, '0');
    final endH = (endTimeInMinutes! ~/ 60).toString().padLeft(2, '0');
    final endM = (endTimeInMinutes! % 60).toString().padLeft(2, '0');
    return "$startH:$startM - $endH:$endM";
  }
}
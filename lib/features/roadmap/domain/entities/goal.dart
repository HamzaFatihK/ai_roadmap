import 'package:ai_roadmap/features/roadmap/domain/entities/action_step.dart';
import 'package:isar/isar.dart';
import 'milestone.dart';

part 'goal.g.dart';

@collection
class Goal {
  Id id = Isar.autoIncrement;

  String? title;       // Hedef Başlığı (Örn: Flutter Öğrenmek)
  String? description; // Motivasyon, Seviye, Notlar buraya birleşik metin olarak gelir
  String? prefix; // Örn: "İ", "Y"
  int? colorValue; // Örn: 0xFF2196F3 (Mavi rengin int karşılığı)

  DateTime? createdAt;

  // Haftalar listesi
  List<Milestone>? milestones;

  Goal({
    this.title,
    this.description,
    this.createdAt,
    this.milestones,
    this.prefix,
    this.colorValue,
  });
}
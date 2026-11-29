import 'package:isar/isar.dart';

part 'action_step.g.dart';

@embedded
class ActionStep {
  String? title;
  
  String? description;

  // Tahmini süre (dk cinsinden)
  int estimatedDuration; 
  
  // Tamamlandı mı?
  bool isCompleted;
  
  // Eğer NULL ise -> Görev "Havuzda" demektir.
  // Eğer Tarih varsa -> Görev "Takvimde" demektir.
  DateTime? scheduledDate;
  
  // Görev Tipi: 'one_time', 'recurring', 'assessment'
  // Renklendirme için kullanıyoruz.
  String? type; 

  ActionStep({
    this.title,
    this.estimatedDuration = 60,
    this.isCompleted = false,
    this.scheduledDate, // Varsayılan null (Havuzda başlar)
    this.type = 'one_time',
    this.description, // Yeni eklenen alan
  });
}
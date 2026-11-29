import 'package:isar/isar.dart';
import 'action_step.dart';

part 'milestone.g.dart';

@embedded
class Milestone {
  String? title; // Örn: "Hafta 1: Temel Atma"
  
  List<ActionStep>? steps; // O haftanın görevleri

  Milestone({
    this.title,
    this.steps,
  });
}
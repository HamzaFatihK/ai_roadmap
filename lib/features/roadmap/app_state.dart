import 'package:flutter/material.dart';
import 'domain/entities/goal.dart';

class AppState {
  // Arka planda plan üretiliyor mu?
  static final ValueNotifier<bool> isGeneratingPlan = ValueNotifier(false);
  
  // Üretilen plan hazır olduğunda burada tutulacak
  static final ValueNotifier<Goal?> pendingPlanNotifier = ValueNotifier(null);
  
  // Planı onaylarken geçici verileri saklamak için (Beğenmeme durumu için)
  static Map<String, dynamic>? pendingPlanData; 
}
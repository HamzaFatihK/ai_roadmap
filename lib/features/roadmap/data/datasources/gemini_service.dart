import 'dart:convert';
import 'dart:math'; // RASTGELE SAYI ÜRETMEK İÇİN EKLENDİ
import 'package:flutter/material.dart'; // COLOR SINIFI İÇİN EKLENDİ
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/milestone.dart';
import '../../domain/entities/action_step.dart';
import 'notification_service.dart';

class GeminiService {
  static const String apiKey = 'GEMINI_API_KEY'; 

  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(
      model: 'model_name', 
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
      ),
    );
  }

  // --- YENİ EKLENEN YARDIMCI METOTLAR: RENK VE HARF ---
  String _generatePrefix(String title) {
    if (title.trim().isEmpty) return "H"; 
    return title.trim()[0].toUpperCase();
  }

  int _generateRandomColor() {
    List<Color> niceColors = [
      Colors.blue, Colors.red, Colors.green, Colors.orange,
      Colors.purple, Colors.teal, Colors.pink, Colors.indigo,
      Colors.cyan, Colors.deepOrange, Colors.blueGrey, Colors.brown
    ];
    return niceColors[Random().nextInt(niceColors.length)].value;
  }
  // ----------------------------------------------------

  // Yardımcı: Süre Tahmini
  int _parseWeeks(String text) {
    String lower = text.toLowerCase();
    if (lower.contains('yıl') || lower.contains('sene')) return 52; 
    if (lower.contains('ay')) {
       final digit = RegExp(r'\d+').firstMatch(lower)?.group(0);
       int months = int.tryParse(digit ?? '1') ?? 1;
       return months * 4; 
    }
    if (lower.contains('hafta')) {
       final digit = RegExp(r'\d+').firstMatch(lower)?.group(0);
       return int.tryParse(digit ?? '1') ?? 1;
    }
    return 8; 
  }

  // --- MÜFREDAT OLUŞTURUCU ---
  Future<Goal> createRoadmap({
    required String goal, 
    required String motivation, 
    required String currentLevel, 
    required String durationText, 
    String? extraNotes, 
  }) async {
    try {
      int targetWeeks = _parseWeeks(durationText);
      
      final prompt = """
      Sen uzman bir 'Agile' eğitim koçusun. Kullanıcının hedefine ulaşması için HAFTALIK BİR MEYDAN OKUMA (CHALLENGE) listesi hazırlayacaksın.
      
      TARİH ATAMASI YAPMA. Sadece haftaları ve o hafta tamamlanması gereken görevleri listele.

      --- KULLANICI PROFİLİ ---
      HEDEF: "$goal"
      MEVCUT SEVİYE: "$currentLevel"
      MOTİVASYON: "$motivation"
      SÜRE: "$durationText" (Yaklaşık $targetWeeks Hafta)
      EKSTRA NOTLAR: "${extraNotes ?? 'Yok'}"

      --- İÇERİK KURALLARI ---
      1. SEVİYE ADAPTASYONU: Kullanıcı "$currentLevel". Buna uygun, proje odaklı içerik ver.
      2. YAPI: Toplam $targetWeeks hafta. Her hafta 3-5 görev.
      3. GÖREV TİPLERİ: "one_time" (Tek seferlik), "recurring" (Tekrar eden), "assessment" (Sınav).

      4. JSON FORMATI:
         {
           "weeks": [
             {
               "week_number": 1,
               "title": "Haftanın Teması",
               "tasks": [
                 { 
                   "title": "Görev Adı", 
                   "description": "Bu görevde tam olarak ne yapılacağı, hangi araçların/kaynakların kullanılacağı, örnekler ve pratik ipuçları (Detaylı anlatım).",
                   "estimated_duration": 60,
                   "type": "one_time"
                 }
               ]
             }
           ]
         }
      """;

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      
      String? responseText = response.text;
      if (responseText == null) throw Exception("AI cevap vermedi.");

      responseText = responseText.replaceAll('```json', '').replaceAll('```', '').trim();

      Map<String, dynamic> data;
      try {
        data = jsonDecode(responseText);
      } catch (e) {
        throw Exception("JSON hatası: $responseText");
      }
      
      List<dynamic> weeksJson = data['weeks'] ?? [];
      List<Milestone> milestones = [];

      for (var wJson in weeksJson) {
        List<dynamic> tasksJson = wJson['tasks'] ?? [];
        List<ActionStep> steps = tasksJson.map((sJson) {
          return ActionStep(
            title: sJson['title'] ?? "Adsız Görev",
            description: sJson['description'], // <--- YENİ EKLENEN SATIR
            estimatedDuration: sJson['estimated_duration'] ?? 60, 
            isCompleted: false,
            scheduledDate: null, // TARİH YOK, NULL GİDİYOR
            type: sJson['type'] ?? 'one_time', 
          );
        }).toList();

        milestones.add(Milestone(
          title: "Hafta ${wJson['week_number']}: ${wJson['title'] ?? ''}",
          steps: steps,
        ));
      }

      await NotificationService().showPlanReadyNotification(goal);

      // --- DEĞİŞEN KISIM: PREFIX VE COLOR BURADA EKLENDİ ---
      return Goal(
        title: goal,
        description: "Seviye: $currentLevel\nMotivasyon: $motivation\nSüre: $durationText\nNotlar: ${extraNotes ?? '-'}",
        createdAt: DateTime.now(),
        milestones: milestones,
        prefix: _generatePrefix(goal), // Baş harfi al ("İngilizce" -> "İ")
        colorValue: _generateRandomColor(), // Rastgele hex rengi oluştur
      );
      // ------------------------------------------------------

    } catch (e) {
      if (kDebugMode) print("AI Hatası: $e");
      throw Exception("Müfredat oluşturulamadı: $e");
    }
  }

  // --- TEKİL GÖREV YENİDEN ÜRETİCİ ---
  Future<ActionStep> regenerateSingleTask({
    required String goalTitle,
    required String weekTitle,
    required String rejectedTaskTitle,
    required List<String> currentWeekTasks,
  }) async {
    try {
      final prompt = """
      Sen uzman bir 'Agile' eğitim koçusun. Kullanıcı "$goalTitle" hedefine ulaşmak için bir plan hazırladı.
      Şu an "$weekTitle" aşamasını inceliyor.

      Bu haftanın MEVCUT görevleri şunlar: 
      ${currentWeekTasks.join(', ')}

      KULLANICI ŞU GÖREVİ BEĞENMEDİ VE DEĞİŞTİRMEK İSTİYOR: 
      "$rejectedTaskTitle"

      GÖREVİN: Bu aşamaya uygun, mevcut görevlerle çakışmayan (aynı şeyi tekrarlamayan), mantıklı ve pratik YENİ BİR GÖREV üret.

      ÇIKTI FORMATI (SADECE JSON):
      {
        "title": "Yeni Görev Başlığı",
        "description": "Bu görevde tam olarak ne yapılacağı, hangi araçların/kaynakların kullanılacağı, örnekler ve pratik ipuçları (Detaylı anlatım).",
        "estimated_duration": 45,
        "type": "one_time"
      }
      """;

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      
      String? responseText = response.text;
      if (responseText == null) throw Exception("AI cevap vermedi.");

      responseText = responseText.replaceAll('```json', '').replaceAll('```', '').trim();
      
      Map<String, dynamic> data = jsonDecode(responseText);

      return ActionStep(
        title: data['title'] ?? "Yeni Görev",
        description: data['description'], // <--- YENİ EKLENEN SATIR
        estimatedDuration: data['estimated_duration'] ?? 45,
        isCompleted: false,
        scheduledDate: null,
        type: data['type'] ?? 'one_time',
      );

    } catch (e) {
      if (kDebugMode) print("AI Tekil Görev Hatası: $e");
      throw Exception("Görev yenilenemedi.");
    }
  }
}

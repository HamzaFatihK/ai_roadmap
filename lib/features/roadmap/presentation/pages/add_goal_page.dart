import 'package:ai_roadmap/features/roadmap/app_state.dart';
import 'package:flutter/material.dart';
import '../../data/datasources/gemini_service.dart';

class AddGoalPage extends StatefulWidget {
  const AddGoalPage({super.key});

  @override
  State<AddGoalPage> createState() => _AddGoalPageState();
}

class _AddGoalPageState extends State<AddGoalPage> {
  // Controller'lar
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _motivationController = TextEditingController();
  final TextEditingController _levelController = TextEditingController();      // YENİ: Seviye
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  
  final _formKey = GlobalKey<FormState>();
  final bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _motivationController.dispose();
    _levelController.dispose(); // Unutma
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

Future<void> _submitGoal() async {
    if (_formKey.currentState!.validate()) {
      
      // 1. Durumu "Üretiliyor" yap ve Kullanıcıyı Ana Sayfaya Gönder
      AppState.isGeneratingPlan.value = true;
      Navigator.pop(context); // Anında geri dön!
      
      // Kullanıcının girdiği verileri alalım
      final title = _titleController.text;
      final motivation = _motivationController.text;
      final level = _levelController.text;
      final duration = _durationController.text;
      final notes = _notesController.text;

      // Bu verileri "Beğenmedim" butonu için saklıyoruz
      AppState.pendingPlanData = {
        'title': title, 'motivation': motivation, 
        'level': level, 'duration': duration, 'notes': notes
      };

      try {
        final geminiService = GeminiService();
        
        // 2. ARKA PLANDA ÇALIŞMA (await var ama UI'ı bloklamıyor çünkü sayfa kapandı)
        final generatedGoal = await geminiService.createRoadmap(
          goal: title,
          motivation: motivation,
          currentLevel: level,
          durationText: duration,
          extraNotes: notes,
        );

        // 3. İŞLEM BİTTİ: Bildirimi tetikle
        AppState.pendingPlanNotifier.value = generatedGoal;

      } catch (e) {
        debugPrint("Arka plan AI Hatası: $e");
        // Hata durumunda bildirim de eklenebilir
      } finally {
        AppState.isGeneratingPlan.value = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Hedef Oluştur')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Hedefini Şekillendirelim",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
              const SizedBox(height: 8),
              const Text("Yapay zeka seni tanısın ki boşa vakit kaybetme."),
              const SizedBox(height: 24),
              
              // 1. HEDEF
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Hedefin Nedir?',
                  hintText: 'Örn: C# Öğrenmek',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.flag),
                ),
                validator: (val) => val!.isEmpty ? 'Zorunlu alan' : null,
              ),
              const SizedBox(height: 16),

              // 2. MEVCUT SEVİYE (YENİ)
              TextFormField(
                controller: _levelController,
                decoration: const InputDecoration(
                  labelText: 'Şu Anki Bilgi Seviyen?',
                  hintText: 'Örn: Hiç bilmiyorum / Temelleri biliyorum / Python biliyorum...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.show_chart),
                ),
                validator: (val) => val!.isEmpty ? 'AI nereden başlatacağını bilmeli' : null,
              ),
              const SizedBox(height: 16),

              // 3. MOTİVASYON
              TextFormField(
                controller: _motivationController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Neden İstiyorsun?',
                  hintText: 'Örn: İş bulmak için / Hobi amaçlı',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.psychology),
                ),
                validator: (val) => val!.isEmpty ? 'Zorunlu alan' : null,
              ),
              const SizedBox(height: 16),

              // 4. SÜRE
              TextFormField(
                controller: _durationController,
                decoration: const InputDecoration(
                  labelText: 'Ne Kadar Süren Var?',
                  hintText: 'Örn: 3 Ay',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.timer),
                ),
                validator: (val) => val!.isEmpty ? 'Zorunlu alan' : null,
              ),
              const SizedBox(height: 16),

              // 5. NOTLAR
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Ekstra Notlar (Opsiyonel)',
                  hintText: 'Örn: İngilizcem iyi değil...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note_add),
                ),
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _isLoading ? null : _submitGoal,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Planı Oluştur", style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
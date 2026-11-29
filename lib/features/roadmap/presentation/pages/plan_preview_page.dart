import 'package:flutter/material.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/action_step.dart';
import '../../data/datasources/local_database_service.dart';
import '../../data/datasources/gemini_service.dart';
import '../../app_state.dart';
import '../../data/datasources/notification_service.dart'; // BİLDİRİM İMPORTU
class PlanPreviewPage extends StatefulWidget {
  final String goalTitle;
  final String motivation;
  final String currentLevel;
  final String duration;
  final String? notes;
  final Goal initialGoal;

  const PlanPreviewPage({
    super.key, 
    required this.initialGoal,
    required this.goalTitle,
    required this.motivation,
    required this.currentLevel,
    required this.duration,
    this.notes,
  });

  @override
  State<PlanPreviewPage> createState() => _PlanPreviewPageState();
}

class _PlanPreviewPageState extends State<PlanPreviewPage> {
  late Goal _currentGoal; 
  bool _isProcessing = false;
  
  // YENİ: Hangi görevin yenilendiğini takip etmek için
  // Format: "weekIndex_stepIndex"
  String? _regeneratingTaskKey; 

  @override
  void initState() {
    super.initState();
    _currentGoal = widget.initialGoal;
  }

  Future<void> _saveAndStart() async {
    setState(() => _isProcessing = true);
    final dbService = LocalDatabaseService();
    await dbService.saveGoal(_currentGoal);

    // YENİ EKLENEN KISIM: Kullanıcı görevleri havuza attı, 1 gün sonrasına takip bildirimi kur.
    await NotificationService().schedulePlanningReminder();

    if (!mounted) return;
    
    Navigator.of(context).popUntil((route) => route.isFirst);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Meydan okuma başladı! Takvimden planlayabilirsin. 🚀")),
    );
  }

  // --- 2. PLANI BEĞENMEDİM, ARKA PLANDA TEKRAR OLUŞTUR ---
  Future<void> _regeneratePlan() async {
    // 1. Durumu güncelle (Ana sayfadaki yükleniyor barı için)
    AppState.isGeneratingPlan.value = true;
    AppState.pendingPlanNotifier.value = null; 

    // 2. SAYFAYI ANINDA KAPAT (Sayfa burada ölüyor)
    if (mounted) {
      Navigator.pop(context);
    }

    // 3. ARKA PLANDA ÇALIŞMA (Sayfa kapansa da buralar çalışır)
    try {
      final geminiService = GeminiService();
      
      final newGoal = await geminiService.createRoadmap(
        goal: widget.goalTitle,
        motivation: widget.motivation,
        currentLevel: widget.currentLevel,
        durationText: widget.duration,
        extraNotes: "${widget.notes ?? ''} (Kullanıcı önceki planı beğenmedi, daha farklı bir şey üret.)", 
      );

      // İşlem bitince yeni planı bildirime gönder
      AppState.pendingPlanNotifier.value = newGoal;

    } catch (e) {
      debugPrint("Arka plan AI Hatası (Yeniden Üretim): $e");
    } finally {
      // Sadece global state'i güncelliyoruz
      AppState.isGeneratingPlan.value = false;
      
      // KESİNLİKLE BURADA setState() KULLANMIYORUZ!
      // Çünkü sayfa 2. adımda kapandı.
    }
  }

  void _deleteTask(int weekIndex, int stepIndex) {
    setState(() {
      _currentGoal.milestones![weekIndex].steps!.removeAt(stepIndex);
    });
  }

  // --- YENİ: TEKİL GÖREVİ YENİLEME FONKSİYONU ---
  Future<void> _regenerateSingleTask(int weekIndex, int stepIndex) async {
    final milestone = _currentGoal.milestones![weekIndex];
    final rejectedStep = milestone.steps![stepIndex];
    
    // O haftadaki DİĞER görevlerin isimlerini al (Çakışma olmasın diye AI'a göndereceğiz)
    List<String> currentTaskNames = milestone.steps!
      .where((s) => s != rejectedStep)
      .map((s) => s.title ?? "")
      .toList();

    setState(() {
      _regeneratingTaskKey = "${weekIndex}_$stepIndex"; // Yükleniyor animasyonu başlasın
    });

    try {
      final geminiService = GeminiService();
      ActionStep newStep = await geminiService.regenerateSingleTask(
        goalTitle: _currentGoal.title ?? widget.goalTitle,
        weekTitle: milestone.title ?? "Hafta",
        rejectedTaskTitle: rejectedStep.title ?? "",
        currentWeekTasks: currentTaskNames,
      );

      // Görevi yenisiyle değiştir
      setState(() {
        _currentGoal.milestones![weekIndex].steps![stepIndex] = newStep;
      });

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Görev yenilenemedi: $e")));
      }
    } finally {
      setState(() {
        _regeneratingTaskKey = null; // Yükleniyor animasyonu dursun
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Planını İncele")),
      body: _isProcessing 
      ? const Center(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [CircularProgressIndicator(), SizedBox(height: 16), Text("Kaydediliyor...")],
        ))
      : Column(
        children: [
          // Bilgi Kartı
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.deepPurple.shade50,
            child: Row(
              children: [
                const Icon(Icons.psychology, size: 32, color: Colors.deepPurple),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_currentGoal.title ?? "Hedef", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Text("Beğenmediğin görevleri 🔄 ile yeniletebilir veya kaydırıp silebilirsin.", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Görev Listesi
          Expanded(
            child: ListView.builder(
              itemCount: _currentGoal.milestones?.length ?? 0,
              itemBuilder: (context, weekIndex) {
                final week = _currentGoal.milestones![weekIndex];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ExpansionTile(
                    initiallyExpanded: weekIndex == 0, 
                    title: Text(week.title ?? "Hafta ${weekIndex + 1}", style: const TextStyle(fontWeight: FontWeight.bold)),
                    leading: CircleAvatar(backgroundColor: Colors.deepPurple.shade100, child: Text("${weekIndex + 1}")),
                    
                    children: week.steps!.asMap().entries.map((entry) {
                      int stepIndex = entry.key;
                      var step = entry.value;
                      String currentKey = "${weekIndex}_$stepIndex";
                      bool isRegenerating = _regeneratingTaskKey == currentKey; // Bu görev mi yenileniyor?

                      return Dismissible(
                        key: UniqueKey(),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => _deleteTask(weekIndex, stepIndex),
                        child: ListTile(
                          leading: const Icon(Icons.circle_outlined, size: 12, color: Colors.grey),
                          
                          // Görev adı ve süresi
                          title: Text(step.title ?? "", style: TextStyle(fontSize: 14, color: isRegenerating ? Colors.grey : Colors.black)),
                          subtitle: Text("${step.estimatedDuration} dk", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                          
                          // YENİLEME BUTONU
                          trailing: isRegenerating 
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                            : IconButton(
                                icon: const Icon(Icons.autorenew, color: Colors.blue),
                                onPressed: () => _regenerateSingleTask(weekIndex, stepIndex),
                                tooltip: "Yapay zekaya başka bir görev ürettir",
                              ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),

          // Alt Butonlar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _regeneratePlan,
                    icon: const Icon(Icons.refresh, color: Colors.red),
                    label: const Text("Tümünü Yenile", style: TextStyle(color: Colors.red, fontSize: 13)),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), side: const BorderSide(color: Colors.red)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _saveAndStart,
                    icon: const Icon(Icons.check, color: Colors.white),
                    label: const Text("Planı Onayla", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
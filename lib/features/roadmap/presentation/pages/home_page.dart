import 'package:flutter/material.dart';
import '../../data/datasources/local_database_service.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/milestone.dart'; 
import 'add_goal_page.dart';
import 'plan_preview_page.dart'; // Önizleme sayfası
import 'package:ai_roadmap/features/roadmap/app_state.dart'; // Yeni oluşturduğumuz state dosyası
import '../../data/datasources/notification_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final LocalDatabaseService _dbService = LocalDatabaseService();
  List<Goal> _goals = [];
  bool _isLoading = true;

  @override
void initState() {
  super.initState();
  _loadGoals();
  // Uygulama açılınca izni burada sor
  NotificationService().requestPermissions();
}

  Future<void> _loadGoals() async {
    final goals = await _dbService.getAllGoals();
    setState(() {
      _goals = goals;
      _isLoading = false;
    });
  }

  void _navigateToAddGoal() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddGoalPage()),
    );

    if (result != null) {
      _loadGoals();
    }
  }

  Future<void> _deleteGoal(Goal goal) async {
    await _dbService.deleteGoal(goal.id);
    _loadGoals();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hedef silindi')),
      );
    }
  }

  void _showEditGoalDialog(Goal goal) {
    final titleCtrl = TextEditingController(text: goal.title);
    final descCtrl = TextEditingController(text: goal.description);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hedefi Düzenle"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: "Hedef Başlığı"),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: "Açıklama"),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal"),
          ),
          ElevatedButton(
            onPressed: () async {
              goal.title = titleCtrl.text;
              goal.description = descCtrl.text;
              await _dbService.saveGoal(goal);
              _loadGoals();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Kaydet"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hedeflerim'),
        centerTitle: true,
        // --- BİLDİRİM TEST BUTONU BURAYA EKLENDİ ---
        /*actions: [
          IconButton(
  icon: const Icon(Icons.notifications), // Senin mevcut zil ikonun
  onPressed: () async {
    // 1 dakikalık testi başlat
    await NotificationService().scheduleTestNotification();
    
    // Ekranda küçük bir uyarı gösterelim ki bastığımızı bilelim
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Test başladı! Telefonu masaya bırak ve 1 dk bekle... ⏳")),
      );
    }
  },
)
        ]*/
        // ------------------------------------------
      ),
      // BODY KISMINI COLUMN İLE SARMALADIK
      body: Column(
        children: [
          
          // --- BİLDİRİM 1: YÜKLENİYOR ---
          ValueListenableBuilder<bool>(
            valueListenable: AppState.isGeneratingPlan,
            builder: (context, isGenerating, child) {
              if (isGenerating) {
                return Container(
                  width: double.infinity,
                  color: Colors.blue.shade50,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: const Row(
                    children: [
                      SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                      SizedBox(width: 16),
                      Text("Yapay zeka planını hazırlıyor...", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),

          // --- BİLDİRİM 2: PLAN HAZIR ---
          ValueListenableBuilder<Goal?>(
            valueListenable: AppState.pendingPlanNotifier,
            builder: (context, pendingGoal, child) {
              if (pendingGoal != null && !AppState.isGeneratingPlan.value) {
                return Container(
                  width: double.infinity,
                  color: Colors.green.shade50,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text("🎉 Yeni planın hazır!", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green, 
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        onPressed: () {
                          // Bildirime tıklanınca Önizleme Sayfasını aç
                          final data = AppState.pendingPlanData!;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PlanPreviewPage(
                                initialGoal: pendingGoal,
                                goalTitle: data['title'],
                                motivation: data['motivation'],
                                currentLevel: data['level'],
                                duration: data['duration'],
                                notes: data['notes'],
                              ),
                            ),
                          ).then((_) {
                            // Önizleme sayfasından dönünce (onaylasa da reddetse de) bildirimi temizle
                            AppState.pendingPlanNotifier.value = null;
                            _loadGoals(); // Ana listeyi tazele
                          });
                        },
                        child: const Text("İncele"),
                      )
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),

          // --- SENİN MEVCUT TASARIMIN (Değiştirilmedi) ---
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _goals.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.flag_outlined, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              "Henüz bir hedefin yok.",
                              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 8),
                            const Text("Hemen yeni bir yol haritası oluştur!"),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _goals.length,
                        itemBuilder: (context, index) {
                          final goal = _goals[index];

                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 16),
                            color: const Color(0xFFF8F5FF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Theme(
                              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                              child: ExpansionTile(
                                leading: const Icon(Icons.flag, color: Colors.deepPurple),
                                title: Text(
                                  goal.title ?? "Başlıksız Hedef",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.black87,
                                  ),
                                ),
                                subtitle: Text(
                                  "${goal.milestones?.length ?? 0} Haftalık Plan",
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                                trailing: PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert),
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showEditGoalDialog(goal);
                                    } else if (value == 'delete') {
                                      _deleteGoal(goal);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Row(children: [Icon(Icons.edit, color: Colors.blue), SizedBox(width: 8), Text("Düzenle")]),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(children: [Icon(Icons.delete, color: Colors.red), SizedBox(width: 8), Text("Sil")]),
                                    ),
                                  ],
                                ),
                                children: [
                                  if (goal.milestones != null)
                                    ...goal.milestones!.asMap().entries.map((entry) {
                                      int weekIndex = entry.key;
                                      Milestone week = entry.value;

                                      bool isDone = false;
                                      if (week.steps != null && week.steps!.isNotEmpty) {
                                        isDone = week.steps!.every((s) => s.isCompleted);
                                      }

                                      return ListTile(
                                        dense: true,
                                        leading: Icon(
                                          isDone ? Icons.check_circle : Icons.circle_outlined,
                                          color: isDone ? Colors.green : Colors.grey,
                                          size: 20,
                                        ),
                                        title: Text(
                                          week.title ?? "Hafta ${weekIndex + 1}",
                                          style: TextStyle(
                                            fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
                                            color: isDone ? Colors.green.shade700 : Colors.black87,
                                            decoration: isDone ? TextDecoration.lineThrough : null,
                                          ),
                                        ),
                                        trailing: isDone
                                            ? const Text("Tamamlandı", style: TextStyle(color: Colors.green, fontSize: 12))
                                            : null,
                                      );
                                    }),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddGoal,
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
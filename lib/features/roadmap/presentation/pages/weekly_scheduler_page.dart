import 'package:flutter/material.dart';
import '../../data/datasources/local_database_service.dart';
import '../../domain/entities/action_step.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/user_routine.dart';
import '../widgets/scheduler_widgets.dart';
import '../../data/datasources/notification_service.dart'; // BİLDİRİM İMPORTU EKLENDİ
class WeeklySchedulerPage extends StatefulWidget {
  const WeeklySchedulerPage({super.key});

  @override
  State<WeeklySchedulerPage> createState() => _WeeklySchedulerPageState();
}

class _WeeklySchedulerPageState extends State<WeeklySchedulerPage> {
  final LocalDatabaseService _dbService = LocalDatabaseService();
  
  final DateTime _weekStartDate = _getStartOfWeek(DateTime.now());

  List<ActionStep> _unscheduledTasks = [];
  List<ActionStep> _scheduledTasks = [];
  List<UserRoutine> _routines = [];
  
  // YENİ: Görev Numaraları Haritası
  // YENİ: Görev Etiketleri (Örn: İ1, Y3) ve Renk Haritaları
  final Map<ActionStep, String> _taskLabelMap = {}; 
  final Map<ActionStep, Color> _taskColorMap = {};
  
  final Map<ActionStep, Goal> _taskParentMap = {};
  final Set<ActionStep> _unsavedSteps = {};
  final Set<ActionStep> _rolloverTasks = {};

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  static DateTime _getStartOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final goals = await _dbService.getAllGoals();
    final routines = await _dbService.getAllRoutines();

    List<ActionStep> pool = [];
    List<ActionStep> calendar = [];
    _taskParentMap.clear();
    _taskLabelMap.clear(); // YENİ
    _taskColorMap.clear(); // YENİ
    _unsavedSteps.clear();
    _rolloverTasks.clear();

    DateTime now = DateTime.now();
    // Bugünün Pazartesisi (Saat 00:00)
    DateTime currentMonday = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));

    for (var goal in goals) {
      // --- YENİ EKLENEN: HER HEDEF İÇİN SAYAÇ SIFIRLANIR VE RENK BELİRLENİR ---
      int stepCounter = 1; 
      String prefix = goal.prefix ?? "H"; // Eski hedefler için varsayılan 'H'
      Color goalColor = goal.colorValue != null ? Color(goal.colorValue!) : Colors.deepPurple; // Eski hedefler için mor
      // ------------------------------------------------------------------------
      if (goal.milestones != null && goal.milestones!.isNotEmpty) {
        
        int currentWeekIndex = 0;
        if (goal.createdAt != null) {
          // Hedefin kurulduğu günün Pazartesisi
          DateTime created = goal.createdAt!;
          DateTime baseMonday = DateTime(created.year, created.month, created.day).subtract(Duration(days: created.weekday - 1));
          
          // Kaç Pazartesi geçti?
          currentWeekIndex = currentMonday.difference(baseMonday).inDays ~/ 7;
        }

        // Sınırları aşmamak için koruma
        if (currentWeekIndex < 0) currentWeekIndex = 0;
        if (currentWeekIndex >= goal.milestones!.length) {
          currentWeekIndex = goal.milestones!.length - 1; 
        }

        // Geçmiş haftaları ve şimdiki haftayı tara (Geçmişte kalanları bulmak için)
        for (int w = 0; w <= currentWeekIndex; w++) {
          var milestone = goal.milestones![w];
          
          if (milestone.steps != null) {
            for (var step in milestone.steps!) {
              _taskParentMap[step] = goal;
              _taskLabelMap[step] = "$prefix$stepCounter"; // Örn: "İ1", "Y3"
              _taskColorMap[step] = goalColor; // Renk haritası
              stepCounter++; 

              bool isPastWeek = w < currentWeekIndex;

              // EĞER GEÇMİŞ HAFTAYSA VE BİTMEDİYSE
              if (isPastWeek && !step.isCompleted) {
                _rolloverTasks.add(step); // Eski görev olarak işaretle
                
                // Görevin tarihi geçmişte kalmışsa, koparıp havuza fırlat!
                if (step.scheduledDate != null && step.scheduledDate!.isBefore(_weekStartDate)) {
                  step.scheduledDate = null;
                  _unsavedSteps.add(step); // Takvime "Kaydet" butonu çıksın ki DB'de de güncellensin
                }
              }

              // Görevi Havuza veya Takvime ekle
              // (Geçmiş haftalarda TAMAMLANAN görevler bu takvimde görünmez, sadece bitmeyenler gelir)
              if (!isPastWeek || _rolloverTasks.contains(step)) {
                if (step.scheduledDate == null) {
                  pool.add(step);
                } else {
                  calendar.add(step);
                }
              }
            }
          }
        }
      }
    }

    if (mounted) {
      setState(() {
        _routines = routines;
        _unscheduledTasks = pool;
        _scheduledTasks = calendar;
        _isLoading = false;
      });

      // --- YENİ EKLENEN: HAVUZ DOLUYSA SALI DÜRTMESİNİ KUR ---
      if (_unscheduledTasks.isNotEmpty) {
        NotificationService().scheduleWeeklyPoolReminder();
      } else {
        // Havuz boşsa (kullanıcı her şeyi planladıysa) sessiz kal, alarmı temizle
        NotificationService().cancelNotification(999);
      }
      // --------------------------------------------------------
      // --- YENİ EKLENEN: HAFTALIK ÖZET HESAPLAMASI VE ALARMI ---
      // Geçmişten sarkan görevlerin sayısı zaten _rolloverTasks listesinde var
      int rolloverCount = _rolloverTasks.length;
      
      // Toplam aktif görevlerden sarkanları çıkarırsak, bu haftanın yeni görevlerini buluruz
      int newTasksCount = pool.length + calendar.length - rolloverCount;

      if (rolloverCount > 0 || newTasksCount > 0) {
        // Eğer elinde herhangi bir görev varsa, Pazartesi 09:00 için alarmı kur
        NotificationService().scheduleWeeklySummary(
          newTasks: newTasksCount, 
          rolloverTasks: rolloverCount,
        );
      } else {
        // Hedefi yoksa Pazartesi sabahı rahatsız etme
        NotificationService().cancelNotification(888);
      }
      // --------------------------------------------------------
    }
    // --- YENİ EKLENEN: GÜNLÜK SABAH ÖZETLERİ (ÖNÜMÜZDEKİ 7 GÜN İÇİN) ---

      // Bugünden başlayıp önümüzdeki 7 günü tek tek kontrol ediyoruz
      for (int i = 0; i < 7; i++) {
        DateTime targetDate = now.add(Duration(days: i));

        // O gün için takvimde kaç tane aktif görev var hesaplıyoruz
        int dailyTaskCount = calendar.where((t) => 
            t.scheduledDate != null && 
            t.scheduledDate!.day == targetDate.day && 
            t.scheduledDate!.month == targetDate.month &&
            t.scheduledDate!.year == targetDate.year
        ).length;

        // Bildirim servisine gönderiyoruz (Servis sıfırsa iptal eder, değilse kurar)
        NotificationService().scheduleMorningSummary(date: targetDate, taskCount: dailyTaskCount);
      }
      // ----------------------------------------------------------------
  }

  // weekly_scheduler_page.dart içindeki _onTaskDropped:
  void _onTaskDropped(ActionStep task, DateTime dropDate, int hour, int minute) { // minute eklendi
    // --- HATA ÇÖZÜMÜ: TARİH DEĞİŞMEDEN ÖNCE ESKİ ALARMLARI YOK ET ---
    NotificationService().cancelNotification(task.hashCode);
    NotificationService().cancelNotification(task.hashCode + 100000);
    // ---------------------------------------------------------------
    DateTime newDate = DateTime(dropDate.year, dropDate.month, dropDate.day, hour, minute); // minute eklendi

    setState(() {
      _unscheduledTasks.remove(task);
      _scheduledTasks.remove(task); 
      task.scheduledDate = newDate;
      _scheduledTasks.add(task);
      _unsavedSteps.add(task);
    });
  }

  Future<void> _confirmAndSave() async {
    if (_unsavedSteps.isEmpty) return;
    setState(() => _isLoading = true);

    Set<Goal> goalsToUpdate = {};
    for (var step in _unsavedSteps) {
      final parent = _taskParentMap[step];
      if (parent != null) goalsToUpdate.add(parent);

      // --- YENİ EKLENEN: GÖREV BİLDİRİMİNİ KUR ---
      if (step.scheduledDate != null && step.scheduledDate!.isAfter(DateTime.now())) {
        
        // 1. MEVCUT KODUN: 15 Dk Öncesi İçin
        await NotificationService().scheduleTaskReminder(
          taskId: step.hashCode, 
          taskName: step.title ?? "Görev",
          scheduledTime: step.scheduledDate!,
        );

        // 2. YENİ EKLENEN KISIM: Gün Sonu (21:00) Raporu İçin
        await NotificationService().scheduleEndOfDayReminder(
          taskId: step.hashCode, 
          taskName: step.title ?? "Görev",
          scheduledDate: step.scheduledDate!,
        );
      }
      // ------------------------------------------
    }

    for (var goal in goalsToUpdate) {
      await _dbService.saveGoal(goal);
    }

    // --- YENİ EKLENEN: HAVUZ KONTROLÜ VE BİLDİRİM İPTALİ ---
    // Eğer kaydedilmemiş adım kalmadıysa ve havuzdaki görev sayısı 0 ise 
    // "Plan yapmayı unutma" bildirimini iptal et.
    if (_unscheduledTasks.isEmpty) {
      await NotificationService().cancelNotification(999);
      debugPrint("✅ Kullanıcı tüm planlarını yaptı, takip bildirimi iptal edildi.");
    }
    // --------------------------------------------------------

    await _loadData(); // Yeniden yükle (Numaralar sıfırlanabilir, sorun değil)

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Plan başarıyla kaydedildi! ✅"), backgroundColor: Colors.green),
      );
    }
  }
  // --- YENİ EKLENEN: GÖREVİ DÜZENLEME (EDIT) ---
  Future<void> _editTask(ActionStep step) async {
    TextEditingController titleController = TextEditingController(text: step.title);
    TextEditingController durationController = TextEditingController(text: step.estimatedDuration.toString());

    bool? save = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Görevi Düzenle"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Görev Adı"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: durationController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Süre (Dakika)", suffixText: "dk"),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("İptal")),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Kaydet"),
          ),
        ],
      ),
    );

    if (save == true) {
      setState(() {
        step.title = titleController.text;
        step.estimatedDuration = int.tryParse(durationController.text) ?? step.estimatedDuration;
        _unsavedSteps.add(step); // Takvime "Kaydet" butonu çıksın ki DB'de de güncellensin
      });
      
      // Eğer görev takvimdeyse (havuzda değilse), hemen DB'ye kaydet ve yeniden yükle
      if (step.scheduledDate != null) {
          final parent = _taskParentMap[step];
          if (parent != null) await _dbService.saveGoal(parent);
          await _loadData();
      }
    }
  }

  // --- YENİ EKLENEN: GÖREVİ TAMAMEN SİLME (DELETE) - ZIRHLI VERSİYON ---
  Future<void> _deleteTask(ActionStep step) async {
    // 1. Kullanıcıdan onay isteyelim (Yanlışlıkla basmasın)
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Görevi Sil", style: TextStyle(color: Colors.red)),
        content: const Text("Bu görevi tamamen silmek istediğine emin misin? Bu işlem geri alınamaz."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("İptal")),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true), 
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Sil", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      // 2. Önce o göreve ait tüm hayalet bildirimleri (15dk ve 21:00) yok et
      await NotificationService().cancelNotification(step.hashCode);
      await NotificationService().cancelNotification(step.hashCode + 100000);

      // 3. Veritabanından (Goal üzerinden) görevi bul ve kopart
      final parent = _taskParentMap[step];
      if (parent != null) {
        for (var milestone in parent.milestones ?? []) {
          if (milestone.steps != null && milestone.steps!.contains(step)) {
            
            // --- HATA ÇÖZÜMÜ: Sabit listeyi zorlamak yerine, sildiğimiz eleman hariç YENİ bir liste oluşturuyoruz ---
            milestone.steps = milestone.steps!.where((s) => s != step).toList();
            // -------------------------------------------------------------------------------------------------------

            await _dbService.saveGoal(parent); // Hedefi güncellenmiş haliyle kaydet
            break; // Görevi bulup sildiğimize göre döngüden çık
          }
        }
      }
    } catch (e) {
      debugPrint("❌ Silme İşlemi Hatası: $e");
    } finally {
      // 4. Hata olsa da olmasa da arayüzü tazele (Uygulama dönme ekranında KALMASIN)
      await _loadData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Görev başarıyla silindi. 🗑️"), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  // --- DETAY GÖSTERME (POP-UP) ---
  void _showTaskDetails(ActionStep step) {
    String label = _taskLabelMap[step] ?? "?"; // Artık int değil, String alıyoruz
    Color taskColor = _taskColorMap[step] ?? Colors.deepPurple; // Rengimizi de çektik.contains(step);
    
    // --- YANLIŞLIKLA SİLİNEN VE GERİ GETİRDİĞİMİZ KISIM ---
    bool isDraft = _unsavedSteps.contains(step);
    bool isInPool = step.scheduledDate == null;
    bool isRollover = _rolloverTasks.contains(step);
    // ------------------------------------------------------

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              CircleAvatar(
                backgroundColor: taskColor, // Artık hedefin kendi rengi!
                child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)), // $number yerine label
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Text(
                    step.title ?? "Görev", 
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.3),
                    // maxLines kısıtlamasını tamamen sildik! Artık metin ne kadar uzunsa o kadar satır kaplayacak.
                  ),
                ),
              ),
              // --- YENİ EKLENEN: DÜZENLE VE SİL İKONLARI ---
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                onPressed: () {
                  Navigator.pop(context); // Önce mevcut detay pop-up'ını kapat
                  _editTask(step); // Sonra düzenleme formunu aç
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () {
                  Navigator.pop(context); // Önce detay pop-up'ını kapat
                  _deleteTask(step); // Sonra silme onayını aç
                },
              ),
              // ----------------------------------------------
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow(Icons.timer, "${step.estimatedDuration} Dakika"),
              // --- YENİ EKLENEN: DETAYLI AÇIKLAMA GÖSTERİMİ ---
              if (step.description != null && step.description!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade100)
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.lightbulb_outline, size: 16, color: Colors.blue),
                          SizedBox(width: 6),
                          Text("Nasıl Yapılacak?", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blue)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        step.description!, 
                        style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
              // ------------------------------------------------
              const SizedBox(height: 8),
              if(isRollover)
                 const Text("⚠️ Geçmiş haftadan tamamlanmamış görev!", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
              if(isInPool)
                 const Text("Bu görev şu an havuzda. Takvime sürükleyebilirsin.", style: TextStyle(color: Colors.grey, fontSize: 12)),
              if(isDraft && !isInPool)
                 const Text("⚠ Bu yerleştirme henüz kaydedilmedi.", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12)),
              if(step.isCompleted)
                 const Text("✅ Bu görev tamamlandı.", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Kapat", style: TextStyle(color: Colors.grey)),
            ),
            
            // Eğer Takvimdeyse İşlem Butonları Çıksın
            if (!isInPool) ...[
              if (isDraft)
                 ElevatedButton.icon(
                  onPressed: () {
                     setState(() {
                      step.scheduledDate = null;
                      _scheduledTasks.remove(step);
                      _unscheduledTasks.add(step);
                      // Unsaved listesinde kalmaya devam eder
                    });
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.undo, size: 16),
                  label: const Text("Geri Al"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                 )
              else 
                 ElevatedButton.icon(
                  onPressed: () async {
                    setState(() => step.isCompleted = !step.isCompleted);
                    // --- YENİ EKLENEN: BİLDİRİMLERİ İPTAL ET ---
                    if (step.isCompleted) {
                      // Görev bittiyse hem 15 dk alarmını hem 21:00 alarmını sil!
                      await NotificationService().cancelNotification(step.hashCode); 
                      await NotificationService().cancelNotification(step.hashCode + 100000);
                    }
                    // -------------------------------------------
                    final parent = _taskParentMap[step];
                    if(parent != null) await _dbService.saveGoal(parent);
                    if(mounted) Navigator.pop(context);
                  },
                  icon: Icon(step.isCompleted ? Icons.close : Icons.check, size: 16),
                  label: Text(step.isCompleted ? "Geri Al" : "Tamamla"),
                  style: ElevatedButton.styleFrom(backgroundColor: step.isCompleted ? Colors.grey : Colors.green),
                 ),
                 
                 // Takvimden Geri Çekme (Eğer kayıtlıysa)
                 if (!isDraft)
                   TextButton(
                     onPressed: () async {
                      // --- HATA ÇÖZÜMÜ: HAVUZA ATMADAN ÖNCE ALARMLARI YOK ET ---
                        await NotificationService().cancelNotification(step.hashCode);
                        await NotificationService().cancelNotification(step.hashCode + 100000);
                        // ---------------------------------------------------------
                        setState(() {
                          step.scheduledDate = null;
                          _scheduledTasks.remove(step);
                          _unscheduledTasks.add(step);
                        });
                        final parent = _taskParentMap[step];
                        if(parent != null) await _dbService.saveGoal(parent);
                        if(mounted) Navigator.pop(context);
                     }, 
                     child: const Text("Havuza At", style: TextStyle(color: Colors.orange))
                   )
            ]
          ],
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(children: [Icon(icon, size: 16, color: Colors.grey), const SizedBox(width: 8), Text(text)]);
  }
  // --- YENİ EKLENEN: HAFTALIK İLERLEME BARI ---
  Widget _buildProgressBar() {
    // Toplam görevler (Takvimdekiler + Havuzdakiler)
    int totalTasks = _scheduledTasks.length + _unscheduledTasks.length;
    // Tamamlananlar (Sadece takvimde tamamlanmış olanlar)
    int completedTasks = _scheduledTasks.where((t) => t.isCompleted).length;
    
    // Yüzde hesaplama (0'a bölünme hatasını önlemek için kontrol)
    double progress = totalTasks == 0 ? 0.0 : completedTasks / totalTasks;
    int percentage = (progress * 100).toInt();

    // Eğer hiç görev yoksa barı boşuna çizme
    if (totalTasks == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Haftalık İlerleme 🚀", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple, fontSize: 13)),
              Text("%$percentage ($completedTasks/$totalTasks)", style: TextStyle(fontWeight: FontWeight.bold, color: progress == 1.0 ? Colors.green : Colors.grey)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              // Yüzde 100 olunca yeşil, değilse mor olsun
              color: progress == 1.0 ? Colors.green : Colors.deepPurple, 
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Haftalık Planlayıcı", style: TextStyle(fontSize: 18)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : Column(
            children: [
              // 1. İSTATİSTİK BARI (Her zaman en üstte durur)
              _buildProgressBar(),

              // 2. HAVUZ (SADECE İÇİNDE GÖREV VARSA EKRANDA YER KAPLAR)
              if (_unscheduledTasks.isNotEmpty)
                TaskPoolWidget(
                  tasks: _unscheduledTasks, 
                  taskLabels: _taskLabelMap, // YENİ EKLENDİ
                  taskColors: _taskColorMap, // YENİ EKLENDİ
                  rolloverTasks: _rolloverTasks,
                  onTap: _showTaskDetails,
                ),

              // 3. TAKVİM
              Expanded(
                child: SingleChildScrollView(
                  child: WeeklyGridWidget(
                    weekStartDate: _weekStartDate,
                    routines: _routines,
                    scheduledTasks: _scheduledTasks,
                    unsavedTasks: _unsavedSteps,
                    rolloverTasks: _rolloverTasks,
                    taskLabels: _taskLabelMap, // YENİ EKLENDİ
                    taskColors: _taskColorMap, // YENİ EKLENDİ
                    onTaskDropped: _onTaskDropped,
                    onTaskTap: _showTaskDetails,
                  ),
                ),
              ),
            ],
          ),
      
      floatingActionButton: _unsavedSteps.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _confirmAndSave,
              backgroundColor: Colors.deepPurple,
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text("Onayla", style: TextStyle(color: Colors.white)),
            )
          : null,
    );
  }
}
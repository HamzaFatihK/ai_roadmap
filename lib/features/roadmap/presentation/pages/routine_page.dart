import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import '../../data/datasources/local_database_service.dart';
import '../../domain/entities/user_routine.dart';

class RoutinePage extends StatefulWidget {
  const RoutinePage({super.key});

  @override
  State<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends State<RoutinePage> {
  final LocalDatabaseService _dbService = LocalDatabaseService();
  List<UserRoutine> _routines = [];
  bool _isLoading = true;

  // Gün İsimleri Listesi
  final List<String> _days = [
    'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'
  ];

  @override
  void initState() {
    super.initState();
    _loadRoutines();
  }

  Future<void> _loadRoutines() async {
    final routines = await _dbService.getAllRoutines();
    // Rutinleri saate göre sıralayalım ki karışık durmasın
    routines.sort((a, b) => (a.startTimeInMinutes ?? 0).compareTo(b.startTimeInMinutes ?? 0));
    
    if (mounted) {
      setState(() {
        _routines = routines;
        _isLoading = false;
      });
    }
  }

  // Rutin Silme
  Future<void> _deleteRoutine(UserRoutine routine) async {
    await _dbService.deleteRoutine(routine.id);
    _loadRoutines();
  }

  // Hem EKLEME hem DÜZENLEME yapan akıllı pencere
  void _showRoutineModal({UserRoutine? routineToEdit}) {
    String title = routineToEdit?.title ?? "";
    int selectedDayIndex = (routineToEdit?.dayOfWeek ?? 1) - 1; 
    int? startTime = routineToEdit?.startTimeInMinutes;
    int? endTime = routineToEdit?.endTimeInMinutes;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                   Text(
                    routineToEdit == null ? "Yeni Rutin Ekle" : "Rutini Düzenle",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  
                  // 1. Rutin Adı
                  TextFormField(
                    initialValue: title,
                    decoration: const InputDecoration(
                      labelText: "Ne yapıyorsun?",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.event_note),
                    ),
                    onChanged: (val) => title = val,
                  ),
                  const SizedBox(height: 16),

                  // 2. Gün Seçimi
                  DropdownButtonFormField<int>(
                    initialValue: selectedDayIndex,
                    decoration: const InputDecoration(
                      labelText: "Hangi Gün?",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    items: List.generate(7, (index) {
                      return DropdownMenuItem(
                        value: index,
                        child: Text(_days[index]),
                      );
                    }),
                    onChanged: (val) {
                      setModalState(() => selectedDayIndex = val!);
                    },
                  ),
                  const SizedBox(height: 16),

                  // 3. Saat Seçimi
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            TimeOfDay initial = TimeOfDay.now();
                            if(startTime != null) {
                               initial = TimeOfDay(hour: startTime! ~/ 60, minute: startTime! % 60);
                            }
                            final t = await _pickTime(context, initialTime: initial);
                            if (t != null) setModalState(() => startTime = t);
                          },
                          icon: const Icon(Icons.access_time),
                          label: Text(startTime == null 
                            ? "Başlangıç" 
                            : _formatTime(startTime!)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                             TimeOfDay initial = TimeOfDay.now();
                            if(endTime != null) {
                               initial = TimeOfDay(hour: endTime! ~/ 60, minute: endTime! % 60);
                            }
                            final t = await _pickTime(context, initialTime: initial);
                            if (t != null) setModalState(() => endTime = t);
                          },
                          icon: const Icon(Icons.access_time_filled),
                          label: Text(endTime == null 
                            ? "Bitiş" 
                            : _formatTime(endTime!)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 4. Kaydet Butonu
                  ElevatedButton(
                    onPressed: () async {
                      if (title.isNotEmpty && startTime != null && endTime != null) {
                        
                        // ID'siz nesne oluştur
                        final routineToSave = UserRoutine(
                          title: title,
                          dayOfWeek: selectedDayIndex + 1,
                          startTimeInMinutes: startTime,
                          endTimeInMinutes: endTime,
                        );

                        // ID ataması (Update veya Insert)
                        routineToSave.id = routineToEdit?.id ?? Isar.autoIncrement;

                        await _dbService.saveRoutine(routineToSave);
                        
                        // Ekranı yenile
                        _loadRoutines();

                        if (!context.mounted) return;
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(routineToEdit == null ? "Kaydet" : "Güncelle"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Saat Seçici Yardımcı
  Future<int?> _pickTime(BuildContext context, {required TimeOfDay initialTime}) async {
    final t = await showTimePicker(context: context, initialTime: initialTime);
    if (t == null) return null;
    return t.hour * 60 + t.minute;
  }

  // Saat Formatlayıcı (Dakika -> String)
  String _formatTime(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return "${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Haftalık Rutinim'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 7, // 7 Gün için döngü
              itemBuilder: (context, index) {
                final dayName = _days[index];
                final dayId = index + 1; // DB'de günler 1'den başlar

                // Sadece bu güne ait rutinleri filtrele
                final dailyRoutines = _routines.where((r) => r.dayOfWeek == dayId).toList();
                final hasRoutine = dailyRoutines.isNotEmpty;

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  color: const Color(0xFFF0F4FF), // Çok açık mavi arka plan
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Theme(
                    // Çizgileri kaldırmak için tema ayarı
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      // Başlangıçta dolu günler açık gelsin istersen:
                      // initiallyExpanded: hasRoutine, 
                      leading: CircleAvatar(
                        backgroundColor: hasRoutine ? Colors.blue : Colors.grey[300],
                        child: Text(
                          dayName.substring(0, 1), // P, S, Ç...
                          style: TextStyle(
                            color: hasRoutine ? Colors.white : Colors.grey[600], 
                            fontWeight: FontWeight.bold
                          ),
                        ),
                      ),
                      title: Text(
                        dayName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: hasRoutine ? Colors.black87 : Colors.grey[600],
                        ),
                      ),
                      subtitle: Text(
                        hasRoutine ? "${dailyRoutines.length} Rutin" : "Boş",
                        style: TextStyle(color: Colors.blueGrey[400]),
                      ),
                      children: [
                        if (hasRoutine)
                          ...dailyRoutines.map((routine) {
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
                              ),
                              child: ListTile(
                                leading: const Icon(Icons.schedule, color: Colors.blue, size: 20),
                                title: Text(
                                  routine.title ?? "-",
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                subtitle: Text(
                                  routine.timeString,
                                  style: TextStyle(color: Colors.blueGrey[600], fontSize: 12),
                                ),
                                trailing: PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_horiz, color: Colors.grey),
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showRoutineModal(routineToEdit: routine);
                                    } else if (value == 'delete') {
                                      _deleteRoutine(routine);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Row(children: [Icon(Icons.edit, color: Colors.blue, size: 20), SizedBox(width: 8), Text("Düzenle")]),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(children: [Icon(Icons.delete, color: Colors.red, size: 20), SizedBox(width: 8), Text("Sil")]),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          })
                        else
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              "Bu gün için planlanmış bir rutin yok. Dinlenme günü! ☕",
                              style: TextStyle(color: Colors.grey[500], fontStyle: FontStyle.italic),
                            ),
                          ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showRoutineModal(),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/action_step.dart';
import '../../domain/entities/user_routine.dart';

// --- 1. NUMARALI GÖREV HAVUZU ---
class TaskPoolWidget extends StatelessWidget {
  final List<ActionStep> tasks;
  final Map<ActionStep, String> taskLabels; // YENİ: İ1, Y3 gibi metinler
  final Map<ActionStep, Color> taskColors; // YENİ: Hedefin rengi
  final Set<ActionStep> rolloverTasks; 
  final Function(ActionStep) onTap; 

  const TaskPoolWidget({
    super.key, 
    required this.tasks, 
    required this.taskLabels,
    required this.taskColors,
    required this.rolloverTasks,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70, 
      color: Colors.deepPurple.shade50,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Row(
        children: [
          const RotatedBox(
            quarterTurns: 3,
            child: Text("HAVUZ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.deepPurple, letterSpacing: 1.5)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: tasks.isEmpty 
            ? const Center(child: Text("Planlanacak görev kalmadı! 👍", style: TextStyle(color: Colors.grey, fontSize: 12)))
            : ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  
                  // YENİ: Artık sayı değil, Harf+Sayı (Örn: İ1) çekiyoruz
                  final label = taskLabels[task] ?? "?";
                  // YENİ: Hedefin kendi özel rengini çekiyoruz
                  final baseColor = taskColors[task] ?? Colors.deepOrange; 
                  
                  final isRollover = rolloverTasks.contains(task); 
                  
                  // Eğer görev geçmişten sarktıysa (eskiyse) her türlü kırmızı olsun ki uyarsın
                  final finalColor = isRollover ? Colors.red : baseColor;

                  return GestureDetector(
                    onTap: () => onTap(task), 
                    child: Draggable<ActionStep>(
                      data: task,
                      feedback: Material(
                        color: Colors.transparent,
                        child: _buildNumberCircle(label, color: finalColor, isDragging: true),
                      ),
                      childWhenDragging: Opacity(
                        opacity: 0.3,
                        child: _buildNumberCircle(label, color: Colors.grey),
                      ),
                      child: _buildNumberCircle(label, color: Colors.white, textColor: finalColor),
                    ),
                  );
                },
              ),
          ),
        ],
      ),
    );
  }

  // YENİ: Artık int değil, String label alıyor
  Widget _buildNumberCircle(String label, {required Color color, Color? textColor, bool isDragging = false}) {
    return Container(
      width: 40,
      height: 40,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: isDragging ? [const BoxShadow(color: Colors.black26, blurRadius: 10)] : [],
      ),
      alignment: Alignment.center,
      child: Text(
        label, // Değişti
        style: TextStyle(
          fontSize: 16, 
          fontWeight: FontWeight.bold,
          color: textColor ?? Colors.white 
        )
      ),
    );
  }
}

// --- 2. HAFTALIK IZGARA (STACK KATMAN SÜRÜMÜ) ---
class WeeklyGridWidget extends StatelessWidget {
  final DateTime weekStartDate;
  final List<UserRoutine> routines;
  final List<ActionStep> scheduledTasks;
  final Set<ActionStep> unsavedTasks; 
  final Set<ActionStep> rolloverTasks; 
  final Map<ActionStep, String> taskLabels; // YENİ
  final Map<ActionStep, Color> taskColors; // YENİ
  final Function(ActionStep task, DateTime date, int hour, int minute) onTaskDropped; 
  final Function(ActionStep task) onTaskTap;

  const WeeklyGridWidget({
    super.key,
    required this.weekStartDate,
    required this.routines,
    required this.scheduledTasks,
    required this.unsavedTasks,
    required this.rolloverTasks,
    required this.taskLabels,
    required this.taskColors,
    required this.onTaskDropped,
    required this.onTaskTap,
  });

  @override
  Widget build(BuildContext context) {
    final int totalSlots = 16 * 2; // 08:00 - 23:30 (32 Slot)
    final days = List.generate(7, (index) => weekStartDate.add(Duration(days: index)));
    
    const double slotHeight = 35.0;  
    const double dayColumnWidth = 52.0; 

    return Padding(
      padding: const EdgeInsets.only(bottom: 100.0), 
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SOL SAAT SÜTUNU
          SizedBox(
            width: 35,
            child: Column(
              children: [
                const SizedBox(height: 30), 
                ...List.generate(totalSlots, (index) {
                  int hour = 8 + (index ~/ 2);
                  int minute = (index % 2) * 30;
                  bool showText = minute == 0; 
                  return Container(
                    height: slotHeight, 
                    alignment: Alignment.topCenter,
                    padding: const EdgeInsets.only(top: 2),
                    child: showText ? Text("$hour:00", style: const TextStyle(fontSize: 9, color: Colors.grey)) : null,
                  );
                }),
                Container(
                  alignment: Alignment.topCenter,
                  padding: const EdgeInsets.only(top: 2),
                  child: const Text("24:00", style: TextStyle(fontSize: 9, color: Colors.grey)),
                ),
              ],
            ),
          ),
          // SAĞ TAKVİM ALANI
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: days.map((day) {
                  bool isToday = day.day == DateTime.now().day && day.month == DateTime.now().month;
                  final todaysTasks = scheduledTasks.where((t) => t.scheduledDate != null && t.scheduledDate!.day == day.day).toList();

                  return SizedBox(
                    width: dayColumnWidth,
                    child: Column(
                      children: [
                        
                        // GÜN BAŞLIĞI
                        Container(
                          width: dayColumnWidth,
                          height: 40, 
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(2), 
                          decoration: BoxDecoration(
                            color: isToday ? Colors.deepPurple : Colors.white,
                            border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown, 
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('E').format(day), 
                                  style: TextStyle(fontSize: 11, color: isToday ? Colors.white70 : Colors.grey)
                                ),
                                Text(
                                  DateFormat('dd').format(day), 
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isToday ? Colors.white : Colors.black)
                                ),
                              ],
                            ),
                          ),
                        ),
                        // ALT IZGARA VE ÜST GÖREV KATMANI (STACK)
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // 1. KATMAN: ALT IZGARA
                              Column(
                                children: List.generate(totalSlots, (index) {
                                  int hour = 8 + (index ~/ 2);
                                  int minute = (index % 2) * 30;
                                  return _buildBackgroundCell(day, hour, minute, dayColumnWidth, slotHeight);
                                }),
                              ),

                              // 1.5 KATMAN: RUTİNLER
                            ...routines.where((r) => r.dayOfWeek == day.weekday).map((routine) {
                              int startMin = routine.startTimeInMinutes ?? 0;
                              int endMin = routine.endTimeInMinutes ?? 0;
                              int duration = endMin - startMin;

                              if (duration <= 0 || startMin < 8 * 60) return const SizedBox.shrink();

                              double topOffset = ((startMin - 480) / 30.0) * slotHeight;
                              double routineHeight = (duration / 30.0) * slotHeight;

                              return Positioned(
                                top: topOffset,
                                left: 0,
                                right: 0,
                                height: routineHeight,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50.withOpacity(0.9),
                                    border: Border(left: BorderSide(color: Colors.blue.shade400, width: 3)),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                                  child: Text(
                                    routine.title ?? "",
                                    style: TextStyle(fontSize: 8, color: Colors.blue.shade800, fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis, 
                                  ),
                                ),
                              );
                            }).toList(),
                              
                              // 2. KATMAN: GÖREVLER
                              ...todaysTasks.map((task) {
                                int hour = task.scheduledDate!.hour;
                                int minute = task.scheduledDate!.minute;
                                
                                if (hour < 8) return const SizedBox.shrink();

                                double topOffset = ((hour - 8) * 2 + (minute == 30 ? 1 : 0)) * slotHeight;
                                int duration = (task.estimatedDuration > 0) ? task.estimatedDuration : 30;
                                double taskHeight = (duration / 30.0) * slotHeight;

                                bool isUnsaved = unsavedTasks.contains(task);
                                bool isRollover = rolloverTasks.contains(task);
                                
                                // --- YENİ EKLENEN KISIM: RENK VE ETİKET ZEKASI ---
                                String label = taskLabels[task] ?? "?";
                                Color baseColor = taskColors[task] ?? Colors.deepOrange;

                                // Görev bitmişse yeşil, bitmemiş ama eskiyse kırmızı, yeniyse kendi hedefine ait rengini (baseColor) alır
                                Color taskColor = task.isCompleted ? Colors.green : (isRollover ? Colors.red : baseColor);
                                if (isUnsaved) taskColor = Colors.amber; // Kaydedilmemişse hala sarı (uyarı)
                                // -------------------------------------------------

                                Widget taskWidget = Container(
                                  decoration: BoxDecoration(
                                    color: taskColor.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(6),
                                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
                                  ),
                                  alignment: taskHeight > 40 ? Alignment.topCenter : Alignment.center,
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    label, // Artık $number değil label (İ1)
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)
                                  ),
                                );

                                return Positioned(
                                  top: topOffset,
                                  left: 2,
                                  right: 2,
                                  height: taskHeight,
                                  child: GestureDetector(
                                    onTap: () => onTaskTap(task),
                                    child: LongPressDraggable<ActionStep>(
                                      data: task, 
                                      delay: const Duration(milliseconds: 300), 
                                      feedback: Material(
                                        color: Colors.transparent,
                                        child: SizedBox(
                                          width: dayColumnWidth - 4, 
                                          height: taskHeight, 
                                          child: Opacity(opacity: 0.8, child: taskWidget),
                                        ),
                                      ),
                                      childWhenDragging: Opacity(opacity: 0.3, child: taskWidget),
                                      child: taskWidget,
                                    ),
                                  ),
                                );
                              }).toList(), 
                            ],
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundCell(DateTime day, int hour, int minute, double width, double height) {
    int currentTotalMinutes = (hour * 60) + minute;
    final routine = routines.firstWhere(
      (r) => r.dayOfWeek == day.weekday && 
             (r.startTimeInMinutes ?? 0) <= currentTotalMinutes && 
             (r.endTimeInMinutes ?? 0) > currentTotalMinutes,
      orElse: () => UserRoutine(), 
    );
    bool hasRoutine = routine.title != null;

    return DragTarget<ActionStep>(
      onAcceptWithDetails: (details) => onTaskDropped(details.data, day, hour, minute), 
      builder: (context, candidateData, rejectedData) {
        
        Color cellColor = Colors.white;

        if (candidateData.isNotEmpty && !hasRoutine) {
           cellColor = Colors.green.shade50; 
        }
        
        BorderSide rightBorder = BorderSide(color: Colors.grey.shade100);
        BorderSide bottomBorder = minute == 30 ? BorderSide(color: Colors.grey.shade300) : BorderSide(color: Colors.grey.shade100);

        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: cellColor,
            border: Border(right: rightBorder, bottom: bottomBorder),
          ),
        );
      },
    );
  }
}
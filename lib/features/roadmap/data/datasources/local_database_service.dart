import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/user_routine.dart';

class LocalDatabaseService {
  static late Isar _db; // Statik referans

  // --- SINGLETON (Tekil Nesne) MANTIĞI ---
  static final LocalDatabaseService _instance = LocalDatabaseService._internal();
  factory LocalDatabaseService() => _instance;
  LocalDatabaseService._internal();

  // --- BAŞLATICI (Sadece main.dart'tan çağrılır) ---
  static Future<void> initializeDB() async {
    if (Isar.instanceNames.isEmpty) {
      final dir = await getApplicationDocumentsDirectory();
      _db = await Isar.open(
        [GoalSchema, UserRoutineSchema], 
        directory: dir.path,
        inspector: false, // KESİNLİKLE FALSE OLMALI
      );
    } else {
      _db = Isar.getInstance()!;
    }
  }

  // --- HEDEF (GOAL) İŞLEMLERİ ---
  Future<void> saveGoal(Goal goal) async {
    await _db.writeTxn(() async {
      await _db.goals.put(goal);
    });
  }

  Future<List<Goal>> getAllGoals() async {
    return await _db.goals.where().findAll();
  }

  Future<void> deleteGoal(int id) async {
    await _db.writeTxn(() async {
      await _db.goals.delete(id);
    });
  }

  Stream<List<Goal>> watchAllGoals() async* {
    yield* _db.goals.where().watch(fireImmediately: true);
  }

  // --- RUTİN (ROUTINE) İŞLEMLERİ ---
  Future<void> saveRoutine(UserRoutine routine) async {
    await _db.writeTxn(() async {
      await _db.userRoutines.put(routine);
    });
  }

  Future<List<UserRoutine>> getAllRoutines() async {
    return await _db.userRoutines.where().findAll();
  }

  Stream<List<UserRoutine>> watchRoutines() async* {
    yield* _db.userRoutines
        .where()
        .sortByDayOfWeek()
        .thenByStartTimeInMinutes()
        .watch(fireImmediately: true);
  }

  Future<void> deleteRoutine(int id) async {
    await _db.writeTxn(() async {
      await _db.userRoutines.delete(id);
    });
  }
}
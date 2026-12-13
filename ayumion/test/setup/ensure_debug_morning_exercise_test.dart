import 'package:ayumion/features/main_target/application/morning_exercise_main_target.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/user/domain/models/user.dart';
import 'package:ayumion/features/user/domain/repository/user_repository.dart';
import 'package:test/test.dart';

import '../domain/support/fixtures.dart';

void main() {
  late _MemoryUserRepository users;
  late _MemoryMainTargetRepository targets;
  late EnsureDebugMorningExercise ensure;

  setUp(() {
    users = _MemoryUserRepository();
    targets = _MemoryMainTargetRepository();
    ensure = EnsureDebugMorningExercise(users, targets);
  });

  test('空なら朝の運動を保存する', () async {
    await ensure.execute();

    expect(targets.stored, hasLength(1));
    final MainTarget stored = targets.stored.single;
    expect(stored.vision, morningExerciseVision);
    expect(stored.id, 1);
    expect(stored.userId, 1);
    expect(
      stored.sections.map((section) => section.action.definition.content),
      <String>['毎朝5分歩く', '毎朝10分歩く', '毎朝20分歩く'],
    );
    expect(targets.saveCount, 1);
  });

  test('同じ目指す姿が既にあれば保存しない', () async {
    await targets.save(morningExerciseMainTarget());
    targets.saveCount = 0;

    await ensure.execute();

    expect(targets.saveCount, 0);
    expect(targets.stored, hasLength(1));
  });

  test('別のメインターゲットがあっても朝の運動が無ければ足す', () async {
    await targets.save(sampleMainTarget());

    await ensure.execute();

    expect(targets.stored, hasLength(2));
    expect(
      targets.stored.singleWhere((target) => target.vision == '毎日読む').id,
      1,
    );
    final MainTarget morning = targets.stored.singleWhere(
      (MainTarget target) => target.vision == morningExerciseVision,
    );
    expect(morning.id, 2);
    expect(morning.sections.first.id, 2);
    expect(morning.sections.first.action.id, 2);
    expect(morning.subTargets.first.id, 1);
  });
}

final class _MemoryUserRepository implements UserRepository {
  User? current;

  @override
  Future<User> ensureCurrent() async {
    return current ??= User(id: 1, timezone: 'Asia/Tokyo');
  }

  @override
  Future<User?> findCurrent() async => current;
}

final class _MemoryMainTargetRepository implements MainTargetRepository {
  final List<MainTarget> stored = <MainTarget>[];
  int saveCount = 0;

  @override
  Future<void> delete(int id) async {
    stored.removeWhere((MainTarget target) => target.id == id);
  }

  @override
  Future<MainTarget?> findById(int id) async {
    for (final MainTarget target in stored) {
      if (target.id == id) {
        return target;
      }
    }
    return null;
  }

  @override
  Future<List<MainTarget>> findByUserId(int userId) async {
    return stored
        .where((MainTarget target) => target.userId == userId)
        .toList();
  }

  @override
  Future<void> save(MainTarget target) async {
    saveCount += 1;
    stored.removeWhere((MainTarget item) => item.id == target.id);
    stored.add(target);
  }
}

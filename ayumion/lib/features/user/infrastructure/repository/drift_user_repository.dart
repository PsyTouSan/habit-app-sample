import 'package:ayumion/app/database/app_database.dart';
import 'package:ayumion/features/user/domain/models/user.dart';
import 'package:ayumion/features/user/domain/repository/user_repository.dart';
import 'package:ayumion/features/user/infrastructure/device_timezone.dart';
import 'package:ayumion/features/user/infrastructure/mappers/user_mapper.dart';
import 'package:ayumion/shared/infrastructure/persistence_exception.dart';
import 'package:drift/drift.dart';

final class DriftUserRepository implements UserRepository {
  DriftUserRepository(this._db, {TimezoneSource? timezones})
    : _timezones = timezones ?? const DeviceTimezoneSource();

  final AppDatabase _db;
  final TimezoneSource _timezones;

  @override
  Future<User?> findCurrent() => _readCurrent();

  @override
  Future<User> ensureCurrent() {
    return _db.transaction(() async {
      final User? current = await _readCurrent();
      if (current != null) {
        return current;
      }
      final User created = User(id: 1, timezone: _timezones.read());
      await _db
          .into(_db.users)
          .insert(
            UserMapper.companion(created),
            mode: InsertMode.insertOrIgnore,
          );
      final User? stored = await _readCurrent();
      if (stored == null) {
        throw PersistenceException('ユーザを初期化できませんでした。');
      }
      return stored;
    });
  }

  Future<User?> _readCurrent() async {
    final List<UserRow> rows = await _db.select(_db.users).get();
    if (rows.isEmpty) {
      return null;
    }
    if (rows.length > 1) {
      throw PersistenceException('ユーザは端末に1人です。');
    }
    return UserMapper.toDomain(rows.single);
  }
}

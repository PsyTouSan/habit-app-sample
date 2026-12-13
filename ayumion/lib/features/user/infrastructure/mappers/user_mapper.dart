import 'package:ayumion/app/database/app_database.dart';
import 'package:ayumion/features/user/domain/models/user.dart';
import 'package:drift/drift.dart';

abstract final class UserMapper {
  static User toDomain(UserRow row) {
    return User(id: row.id, timezone: row.timezone);
  }

  static UsersCompanion companion(User user) {
    return UsersCompanion(id: Value(user.id), timezone: Value(user.timezone));
  }
}

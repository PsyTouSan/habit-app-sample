import 'package:drift/drift.dart';

/// 端末の利用者。行は1人だけをリポジトリが保証する。
@DataClassName('UserRow')
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get timezone => text()();
}

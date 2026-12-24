import '../core/storage/db/app_database.dart';

Future<void> bootstrap() async {
  await AppDatabase.instance.init();
}

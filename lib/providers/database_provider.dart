import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_service.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

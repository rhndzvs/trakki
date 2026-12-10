import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Today's date. Tests override it to pin "the current month".
final todayProvider = Provider<DateTime>((ref) => DateTime.now());

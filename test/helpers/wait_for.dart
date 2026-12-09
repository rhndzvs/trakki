import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

/// Waits until [provider] produces a value that matches [test].
Future<T> waitFor<T>(
  ProviderContainer container,
  ProviderListenable<AsyncValue<T>> provider,
  bool Function(T value) test,
) {
  final done = Completer<T>();
  final sub = container.listen<AsyncValue<T>>(provider, (_, next) {
    if (next.hasValue && test(next.requireValue) && !done.isCompleted) {
      done.complete(next.requireValue);
    }
  }, fireImmediately: true);
  return done.future
      .timeout(const Duration(seconds: 5))
      .whenComplete(sub.close);
}

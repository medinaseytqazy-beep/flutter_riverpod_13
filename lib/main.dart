import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'logger_riverpod.dart';
import 'user.dart';

import 'home_page.dart';

part 'main.g.dart';

// Providers
// Provider
// StateProvider
// StateNotifier & StateNotifierProvider
// ChangeNotifierProvider
// FutureProvider
// StreamProvider

@riverpod
String name(NameRef ref) {
  return 'Konstantin Kokorin';
}
// final nameProvider = Provider((ref) => 'Konstantin Kokorin');

// ВНИМАНИЕ: сигнатура fetchUser в кадрах перекрыта подсказкой (виден эксперимент
// с необязательными параметрами intValue/boolValue). Здесь - базовый вариант.
@riverpod
Future<User> fetchUser(FetchUserRef ref, String userId) {
  log('Init: fetchUser($userId)');
  ref.onCancel(() => log('Cancel: fetchUser($userId)'));
  ref.onResume(() => log('Resume: fetchUser($userId)'));
  ref.onDispose(() => log('Dispose: fetchUser($userId)'));

  final link = ref.keepAlive();

  Timer? timer;

  ref.onDispose(() => timer?.cancel());

  ref.onCancel(() {
    timer = Timer(const Duration(seconds: 10), () => link.close());
  });

  ref.onResume(() => timer?.cancel());

  final userRepository = ref.watch(userRepositoryProvider);
  return userRepository.fetchUserData(userId);
}

// final fetchUserProvider = FutureProvider.autoDispose.family(...) - старый вариант закомментирован

@riverpod
Stream stream(StreamRef ref) {
  return Stream.periodic(
      const Duration(seconds: 1), ((computationCount) => computationCount));
}
// final streamProvider = StreamProvider((ref) { ... }); - закомментирован

void main() {
  runApp(ProviderScope(
    observers: [
      LoggerRiverpod(),
    ],
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Flutter Riverpod',
      home: MyHomePage(),
    );
  }
}

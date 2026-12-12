import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/notices/presentation/screens/notices_screen.dart';

final themeModeProvider = NotifierProvider.autoDispose<ThemeModeNotifier, bool>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
  void setTheme(bool value) => state = value;
}

final appRouterProvider = Provider.autoDispose<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const NoticesScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

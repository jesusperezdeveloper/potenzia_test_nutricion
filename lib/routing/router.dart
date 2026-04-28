import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../data/repositories/profile_repository.dart';
import '../ui/disclaimer/disclaimer_page.dart';
import '../ui/menu/menu_page.dart';
import '../ui/onboarding/onboarding_page.dart';
import '../ui/recipe/recipe_detail_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const _SplashPage()),
      GoRoute(path: '/disclaimer', builder: (_, __) => const DisclaimerPage()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(path: '/menu', builder: (_, __) => const MenuPage()),
      GoRoute(
        path: '/recipe/:id',
        builder: (_, state) =>
            RecipeDetailPage(recipeId: state.pathParameters['id']!),
      ),
    ],
  );
});

class _SplashPage extends ConsumerStatefulWidget {
  const _SplashPage();
  @override
  ConsumerState<_SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<_SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _decide());
  }

  Future<void> _decide() async {
    final prefs = await SharedPreferences.getInstance();
    final disclaimer = prefs.getBool(prefsDisclaimerAceptado) ?? false;
    if (!disclaimer) {
      if (mounted) context.go('/disclaimer');
      return;
    }
    final perfil = await ProfileRepository().get();
    if (perfil == null) {
      if (mounted) context.go('/onboarding');
      return;
    }
    if (mounted) context.go('/menu');
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

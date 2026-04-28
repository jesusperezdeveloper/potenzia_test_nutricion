import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/disclaimer_repository.dart';
import '../data/repositories/plan_repository.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/recipe_repository.dart';
import '../domain/models/recipe.dart';
import '../domain/models/user_profile.dart';
import '../domain/models/weekly_plan.dart';
import '../domain/services/plan_generator.dart';

final disclaimerRepoProvider = Provider((_) => DisclaimerRepository());
final profileRepoProvider = Provider((_) => ProfileRepository());
final planRepoProvider = Provider((_) => PlanRepository());
final recipeRepoProvider = Provider((_) => RecipeRepository());
final planGeneratorProvider = Provider((_) => PlanGenerator());

final disclaimerAceptadoProvider = FutureProvider<bool>((ref) {
  return ref.watch(disclaimerRepoProvider).isAccepted();
});

final perfilProvider = FutureProvider<UserProfile?>((ref) {
  return ref.watch(profileRepoProvider).get();
});

final planProvider = FutureProvider<WeeklyPlan?>((ref) {
  return ref.watch(planRepoProvider).get();
});

final catalogoProvider = FutureProvider<List<Recipe>>((ref) {
  return ref.watch(recipeRepoProvider).getAll();
});

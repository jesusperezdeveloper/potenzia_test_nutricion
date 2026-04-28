import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../domain/enums.dart';
import '../../domain/models/recipe.dart';

class RecipeRepository {
  List<Recipe>? _cache;
  Map<String, Map<String, dynamic>>? _ciqual;

  Future<void> _ensureLoaded() async {
    if (_cache != null) return;
    final ciqualRaw = await rootBundle.loadString('assets/ciqual.json');
    final recipesRaw = await rootBundle.loadString('assets/recipes.json');
    final ciqualList = jsonDecode(ciqualRaw) as List;
    _ciqual = {
      for (final c in ciqualList)
        (c as Map<String, dynamic>)['ciqual_id'] as String: c,
    };
    final recipesList = jsonDecode(recipesRaw) as List;
    _cache = recipesList
        .map((r) => _parseRecipe(r as Map<String, dynamic>))
        .toList();
  }

  Recipe _parseRecipe(Map<String, dynamic> json) {
    final huecos = (json['huecos'] as List)
        .map((h) => HuecoLabel.fromKey(h as String))
        .toSet();
    final categorias =
        (json['categorias'] as List).map((c) => c as String).toSet();
    final ingredientesRaw = json['ingredientes'] as List;
    final ingredientes = ingredientesRaw.map((i) {
      final m = i as Map<String, dynamic>;
      final cid = m['ciqual_id'] as String;
      final nombre = (_ciqual?[cid]?['nombre_es'] as String?) ?? cid;
      return RecipeIngredient(
        ciqualId: cid,
        nombre: nombre,
        cantidadG: (m['cantidad_g'] as num).toDouble(),
        label: m['label'] as String,
      );
    }).toList();
    return Recipe(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      huecos: huecos,
      categorias: categorias,
      kcal: (json['kcal'] as num).toDouble(),
      gCho: (json['g_cho'] as num).toDouble(),
      gPro: (json['g_pro'] as num).toDouble(),
      gGra: (json['g_gra'] as num).toDouble(),
      pasos: (json['pasos'] as List).map((p) => p as String).toList(),
      ingredientes: ingredientes,
      fuenteMacros: json['fuente_macros'] as String,
    );
  }

  Future<List<Recipe>> getAll() async {
    await _ensureLoaded();
    return _cache!;
  }

  Future<Recipe?> getById(String id) async {
    await _ensureLoaded();
    for (final r in _cache!) {
      if (r.id == id) return r;
    }
    return null;
  }
}

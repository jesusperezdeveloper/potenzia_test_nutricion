import '../enums.dart';

class RecipeIngredient {
  final String ciqualId;
  final String nombre;
  final double cantidadG;
  final String label;

  const RecipeIngredient({
    required this.ciqualId,
    required this.nombre,
    required this.cantidadG,
    required this.label,
  });
}

class Recipe {
  final String id;
  final String nombre;
  final Set<Hueco> huecos;
  final Set<String> categorias;
  final double kcal;
  final double gCho;
  final double gPro;
  final double gGra;
  final List<String> pasos;
  final List<RecipeIngredient> ingredientes;
  final String fuenteMacros;

  const Recipe({
    required this.id,
    required this.nombre,
    required this.huecos,
    required this.categorias,
    required this.kcal,
    required this.gCho,
    required this.gPro,
    required this.gGra,
    required this.pasos,
    required this.ingredientes,
    required this.fuenteMacros,
  });
}

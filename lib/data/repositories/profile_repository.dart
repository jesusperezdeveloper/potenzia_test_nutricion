import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/enums.dart';
import '../../domain/models/user_profile.dart';

class ProfileRepository {
  static const _key = 'user_profile';

  Future<UserProfile?> get() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    final m = jsonDecode(raw) as Map<String, dynamic>;
    return UserProfile(
      sexo: SexoLabel.fromKey(m['sexo'] as String),
      edad: m['edad'] as int,
      pesoKg: (m['peso_kg'] as num).toDouble(),
      alturaCm: m['altura_cm'] as int,
      actividad: ActividadLabel.fromKey(m['actividad'] as String),
      objetivo: ObjetivoLabel.fromKey(m['objetivo'] as String),
      tdeeKcal: m['tdee'] as int,
      targetKcalDia: m['target_kcal'] as int,
      targetGCho: m['target_cho'] as int,
      targetGPro: m['target_pro'] as int,
      targetGGra: m['target_gra'] as int,
      disclaimerAceptadoEn:
          DateTime.parse(m['disclaimer_aceptado_en'] as String),
    );
  }

  Future<void> save(UserProfile p) async {
    final prefs = await SharedPreferences.getInstance();
    final m = {
      'sexo': p.sexo.key,
      'edad': p.edad,
      'peso_kg': p.pesoKg,
      'altura_cm': p.alturaCm,
      'actividad': p.actividad.key,
      'objetivo': p.objetivo.key,
      'tdee': p.tdeeKcal,
      'target_kcal': p.targetKcalDia,
      'target_cho': p.targetGCho,
      'target_pro': p.targetGPro,
      'target_gra': p.targetGGra,
      'disclaimer_aceptado_en': p.disclaimerAceptadoEn.toIso8601String(),
    };
    await prefs.setString(_key, jsonEncode(m));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

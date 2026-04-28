import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../domain/enums.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/services/tdee_calculator.dart';

class OnboardingState {
  final Sexo? sexo;
  final int? edad;
  final double? pesoKg;
  final int? alturaCm;
  final Actividad? actividad;
  final Objetivo? objetivo;

  const OnboardingState({
    this.sexo,
    this.edad,
    this.pesoKg,
    this.alturaCm,
    this.actividad,
    this.objetivo,
  });

  OnboardingState copyWith({
    Sexo? sexo,
    int? edad,
    double? pesoKg,
    int? alturaCm,
    Actividad? actividad,
    Objetivo? objetivo,
  }) =>
      OnboardingState(
        sexo: sexo ?? this.sexo,
        edad: edad ?? this.edad,
        pesoKg: pesoKg ?? this.pesoKg,
        alturaCm: alturaCm ?? this.alturaCm,
        actividad: actividad ?? this.actividad,
        objetivo: objetivo ?? this.objetivo,
      );

  bool stepValido(int step) {
    switch (step) {
      case 0:
        return sexo != null;
      case 1:
        return edad != null && edad! >= edadMin && edad! <= edadMax;
      case 2:
        return pesoKg != null && pesoKg! >= pesoMinKg && pesoKg! <= pesoMaxKg;
      case 3:
        return alturaCm != null &&
            alturaCm! >= alturaMinCm &&
            alturaCm! <= alturaMaxCm;
      case 4:
        return actividad != null;
      case 5:
        return objetivo != null;
    }
    return false;
  }

  UserProfile? toProfile() {
    if (sexo == null ||
        edad == null ||
        pesoKg == null ||
        alturaCm == null ||
        actividad == null ||
        objetivo == null) {
      return null;
    }
    final t = TdeeCalculator.calcularTargets(
      sexo: sexo!,
      edad: edad!,
      pesoKg: pesoKg!,
      alturaCm: alturaCm!,
      actividad: actividad!,
      objetivo: objetivo!,
    );
    return UserProfile(
      sexo: sexo!,
      edad: edad!,
      pesoKg: pesoKg!,
      alturaCm: alturaCm!,
      actividad: actividad!,
      objetivo: objetivo!,
      tdeeKcal: t.tdeeKcal,
      targetKcalDia: t.targetKcalDia,
      targetGCho: t.targetGCho,
      targetGPro: t.targetGPro,
      targetGGra: t.targetGGra,
      disclaimerAceptadoEn: DateTime.now(),
    );
  }
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier() : super(const OnboardingState());

  void setSexo(Sexo s) => state = state.copyWith(sexo: s);
  void setEdad(int? e) => state = state.copyWith(edad: e);
  void setPeso(double? p) => state = state.copyWith(pesoKg: p);
  void setAltura(int? a) => state = state.copyWith(alturaCm: a);
  void setActividad(Actividad a) => state = state.copyWith(actividad: a);
  void setObjetivo(Objetivo o) => state = state.copyWith(objetivo: o);
}

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>(
        (ref) => OnboardingNotifier());

enum Sexo { hombre, mujer }

enum Actividad { sedentario, ligero, moderado, activo, muyActivo }

enum Objetivo { perder, mantener, ganar }

enum Hueco { desayuno, mediaManana, comida, merienda, cena }

enum DiaSemana { lunes, martes, miercoles, jueves, viernes, sabado, domingo }

extension HuecoLabel on Hueco {
  String get label {
    switch (this) {
      case Hueco.desayuno:
        return 'Desayuno';
      case Hueco.mediaManana:
        return 'Media mañana';
      case Hueco.comida:
        return 'Comida';
      case Hueco.merienda:
        return 'Merienda';
      case Hueco.cena:
        return 'Cena';
    }
  }

  String get key {
    switch (this) {
      case Hueco.desayuno:
        return 'desayuno';
      case Hueco.mediaManana:
        return 'media_manana';
      case Hueco.comida:
        return 'comida';
      case Hueco.merienda:
        return 'merienda';
      case Hueco.cena:
        return 'cena';
    }
  }

  static Hueco fromKey(String key) {
    return Hueco.values.firstWhere((h) => h.key == key);
  }
}

extension DiaSemanaLabel on DiaSemana {
  String get label {
    switch (this) {
      case DiaSemana.lunes:
        return 'Lunes';
      case DiaSemana.martes:
        return 'Martes';
      case DiaSemana.miercoles:
        return 'Miércoles';
      case DiaSemana.jueves:
        return 'Jueves';
      case DiaSemana.viernes:
        return 'Viernes';
      case DiaSemana.sabado:
        return 'Sábado';
      case DiaSemana.domingo:
        return 'Domingo';
    }
  }
}

extension SexoLabel on Sexo {
  String get label => this == Sexo.hombre ? 'Hombre' : 'Mujer';
  String get key => this == Sexo.hombre ? 'hombre' : 'mujer';
  static Sexo fromKey(String key) =>
      key == 'hombre' ? Sexo.hombre : Sexo.mujer;
}

extension ActividadLabel on Actividad {
  String get label {
    switch (this) {
      case Actividad.sedentario:
        return 'Sedentario';
      case Actividad.ligero:
        return 'Ligero';
      case Actividad.moderado:
        return 'Moderado';
      case Actividad.activo:
        return 'Activo';
      case Actividad.muyActivo:
        return 'Muy activo';
    }
  }

  String get descripcion {
    switch (this) {
      case Actividad.sedentario:
        return 'Poco o nada de ejercicio';
      case Actividad.ligero:
        return 'Ejercicio ligero 1–3 días/sem';
      case Actividad.moderado:
        return 'Ejercicio moderado 3–5 días/sem';
      case Actividad.activo:
        return 'Ejercicio fuerte 6–7 días/sem';
      case Actividad.muyActivo:
        return 'Ejercicio muy intenso o trabajo físico';
    }
  }

  String get key {
    switch (this) {
      case Actividad.sedentario:
        return 'sedentario';
      case Actividad.ligero:
        return 'ligero';
      case Actividad.moderado:
        return 'moderado';
      case Actividad.activo:
        return 'activo';
      case Actividad.muyActivo:
        return 'muy_activo';
    }
  }

  static Actividad fromKey(String key) {
    return Actividad.values.firstWhere((a) => a.key == key);
  }
}

extension ObjetivoLabel on Objetivo {
  String get label {
    switch (this) {
      case Objetivo.perder:
        return 'Perder peso';
      case Objetivo.mantener:
        return 'Mantener';
      case Objetivo.ganar:
        return 'Ganar peso';
    }
  }

  String get key {
    switch (this) {
      case Objetivo.perder:
        return 'perder';
      case Objetivo.mantener:
        return 'mantener';
      case Objetivo.ganar:
        return 'ganar';
    }
  }

  static Objetivo fromKey(String key) {
    return Objetivo.values.firstWhere((o) => o.key == key);
  }
}

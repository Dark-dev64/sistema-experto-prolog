% ============================================================
%   knowledge_base.pl
%   Base de Conocimiento - Reglas y Pesos de Sintomas
% ============================================================
%
%   Formato de regla:
%   regla(enfermedad(Nombre),
%         [SintomasPositivos],   <- deben estar presentes
%         [SintomasNegativos],   <- no deben estar presentes
%         CF_regla,              <- confianza base de la regla (0.0 - 1.0)
%         Peso)                  <- peso amplificador del diagnostico
%
% ============================================================

:- dynamic fact/2.
:- dynamic symptom_weight/2.

% ---- REGLAS DE DIAGNOSTICO --------------------------------

regla(enfermedad(gripe),
      [sintoma(fiebre), sintoma(tos), sintoma(dolor_cabeza), sintoma(cansancio)],
      [sintoma(perdida_olfato)],
      0.85, 1.0).

regla(enfermedad(neumonia),
      [sintoma(fiebre_alta), sintoma(tos_productiva), sintoma(dolor_pecho), sintoma(dificultad_respirar)],
      [],
      0.75, 1.2).

regla(enfermedad(covid19),
      [sintoma(fiebre), sintoma(tos_seca), sintoma(perdida_olfato), sintoma(cansancio_extremo)],
      [],
      0.90, 1.5).

regla(enfermedad(angina),
      [sintoma(dolor_garganta), sintoma(fiebre), sintoma(manchas_garganta)],
      [sintoma(tos_productiva)],
      0.80, 1.0).

regla(enfermedad(bronquitis),
      [sintoma(tos_productiva), sintoma(dificultad_respirar), sintoma(cansancio)],
      [sintoma(fiebre_alta)],
      0.70, 0.9).

regla(enfermedad(rinitis_alergica),
      [sintoma(mocos), sintoma(estornudos), sintoma(picazon_ojos)],
      [sintoma(fiebre)],
      0.75, 1.0).

% ---- PESOS DE SINTOMAS (mayor = se pregunta primero) ------

symptom_weight(sintoma(fiebre),              10).
symptom_weight(sintoma(fiebre_alta),         10).
symptom_weight(sintoma(perdida_olfato),      10).
symptom_weight(sintoma(dificultad_respirar), 10).
symptom_weight(sintoma(tos_seca),             9).
symptom_weight(sintoma(tos_productiva),       9).
symptom_weight(sintoma(dolor_pecho),          9).
symptom_weight(sintoma(dolor_garganta),       8).
symptom_weight(sintoma(manchas_garganta),     8).
symptom_weight(sintoma(tos),                  8).
symptom_weight(sintoma(cansancio_extremo),    7).
symptom_weight(sintoma(picazon_ojos),         7).
symptom_weight(sintoma(cansancio),            6).
symptom_weight(sintoma(dolor_cabeza),         6).
symptom_weight(sintoma(mocos),                6).
symptom_weight(sintoma(estornudos),           6).
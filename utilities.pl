% ============================================================
%   utilities.pl
%   Utilidades: historial, exportacion, recomendaciones
% ============================================================

:- dynamic diagnosis_history/3.

% ------------------------------------------------------------
% save_diagnosis(+Paciente, +Enfermedad, +CF)
%   Guarda el diagnostico en memoria y en archivo.
% ------------------------------------------------------------
save_diagnosis(Paciente, Disease, CF) :-
    get_time(Now),
    stamp_date_time(Now, DateTime, local),
    assertz(diagnosis_history(Paciente, Disease, CF-DateTime)),
    export_to_file(Paciente, Disease, CF, DateTime).

% ------------------------------------------------------------
% export_to_file(+Paciente, +Enfermedad, +CF, +Fecha)
%   Escribe una linea en diagnosticos.txt.
% ------------------------------------------------------------
export_to_file(Paciente, Disease, CF, DateTime) :-
    catch(
        (   open('diagnosticos.txt', append, File),
            Pct is CF * 100,
            format(File, 'Paciente: ~w | Diagnostico: ~w | Certeza: ~1f% | Fecha: ~w~n',
                   [Paciente, Disease, Pct, DateTime]),
            close(File)
        ),
        _Error,
        writeln('  [!] Advertencia: no se pudo escribir en diagnosticos.txt')
    ).

% ------------------------------------------------------------
% dar_recomendacion(+Enfermedad, +Porcentaje)
%   Imprime el bloque de recomendaciones para cada enfermedad.
% ------------------------------------------------------------
dar_recomendacion(gripe, Pct) :-
    writeln('|  Diagnostico  : Gripe'),
    format( '|  Certeza      : ~d%~n', [Pct]),
    writeln('|  ------------------------------------------------'),
    writeln('|  Recomendaciones:'),
    writeln('|    [*] Reposo absoluto 48-72 horas'),
    writeln('|    [*] Hidratacion abundante (2-3 litros/dia)'),
    writeln('|    [*] Antipireticos si fiebre > 38.5 C'),
    writeln('|    [*] Consulte medico si no mejora en 3 dias').

dar_recomendacion(neumonia, Pct) :-
    writeln('|  Diagnostico  : Neumonia'),
    format( '|  Certeza      : ~d%~n', [Pct]),
    writeln('|  ------------------------------------------------'),
    writeln('|  *** ATENCION: Enfermedad potencialmente grave ***'),
    writeln('|  Recomendaciones:'),
    writeln('|    [!] Acuda a URGENCIAS de inmediato'),
    writeln('|    [!] Requiere antibioticos recetados'),
    writeln('|    [!] No se automedique').

dar_recomendacion(covid19, Pct) :-
    writeln('|  Diagnostico  : COVID-19'),
    format( '|  Certeza      : ~d%~n', [Pct]),
    writeln('|  ------------------------------------------------'),
    writeln('|  *** AISLAMIENTO INMEDIATO REQUERIDO ***'),
    writeln('|  Recomendaciones:'),
    writeln('|    [!] Aislese durante minimo 10 dias'),
    writeln('|    [!] Realize prueba PCR o antigenica'),
    writeln('|    [*] Monitoree saturacion de oxigeno'),
    writeln('|    [!] Urgencias si saturacion < 94%').

dar_recomendacion(angina, Pct) :-
    writeln('|  Diagnostico  : Angina'),
    format( '|  Certeza      : ~d%~n', [Pct]),
    writeln('|  ------------------------------------------------'),
    writeln('|  Recomendaciones:'),
    writeln('|    [*] Consulte medico para cultivo faringeo'),
    writeln('|    [*] Posible tratamiento con antibioticos'),
    writeln('|    [*] Evite bebidas frias y alimentos duros').

dar_recomendacion(bronquitis, Pct) :-
    writeln('|  Diagnostico  : Bronquitis'),
    format( '|  Certeza      : ~d%~n', [Pct]),
    writeln('|  ------------------------------------------------'),
    writeln('|  Recomendaciones:'),
    writeln('|    [*] Reposo y humidificacion del ambiente'),
    writeln('|    [*] Broncodilatadores si hay sibilancias'),
    writeln('|    [*] Evite ambientes con humo o polvo'),
    writeln('|    [*] Consulte medico si persiste mas de 2 semanas').

dar_recomendacion(rinitis_alergica, Pct) :-
    writeln('|  Diagnostico  : Rinitis Alergica'),
    format( '|  Certeza      : ~d%~n', [Pct]),
    writeln('|  ------------------------------------------------'),
    writeln('|  Recomendaciones:'),
    writeln('|    [*] Antihistaminicos (consulte a su farmaceutico)'),
    writeln('|    [*] Identifique y evite el alergeno'),
    writeln('|    [*] Consulte alergologue para pruebas especificas').

dar_recomendacion(_, Pct) :-
    writeln('|  Diagnostico  : Desconocido'),
    format( '|  Certeza      : ~d%~n', [Pct]),
    writeln('|  ------------------------------------------------'),
    writeln('|    [*] Consulte con un medico profesional').

% ------------------------------------------------------------
% explain_diagnosis(+Enfermedad, +CF, -Explicacion)
%   Genera una cadena explicando el razonamiento del diagnostico.
% ------------------------------------------------------------
explain_diagnosis(Disease, CF, Explanation) :-
    regla(enfermedad(Disease), PosPremises, NegPremises, _, _),
    findall(S,
            (member(sintoma(S), PosPremises),
             fact(sintoma(S), CF_s), CF_s > 0.5),
            Presentes),
    findall(S,
            (member(sintoma(S), NegPremises),
             fact(sintoma(S), CF_s), CF_s > 0.5),
            Ausentes),
    Pct is CF * 100,
    format(string(Explanation),
           '  Enfermedad : ~w~n  Certeza    : ~1f%~n  Sintomas presentes    : ~w~n  Ausencia relevante    : ~w',
           [Disease, Pct, Presentes, Ausentes]).
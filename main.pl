% ============================================================
%   main.pl
%   Punto de Entrada Principal del Sistema Experto
%
%   Para iniciar:
%     $ swipl main.pl
%   O desde el interprete:
%     ?- [main].
%     ?- start.
% ============================================================

:- use_module(library(lists)).

:- [knowledge_base].
:- [inference_engine].
:- [utilities].
:- [user_interface].

% ------------------------------------------------------------
% diagnose(+Paciente)
%   Flujo principal de diagnostico:
%   1. Limpia hechos anteriores
%   2. Pregunta sintomas priorizados
%   3. Calcula y muestra diagnosticos con CF > 10%
% ------------------------------------------------------------
diagnose(Paciente) :-
    retractall(fact(_, _)),
    nl,
    writeln('+==================================================+'),
    writeln('|         INICIANDO DIAGNOSTICO MEDICO            |'),
    writeln('+==================================================+'),
    format('|  Paciente : ~w~n', [Paciente]),
    writeln('+==================================================+'),
    nl,
    writeln('  Instrucciones:'),
    writeln('    Responda cada pregunta escribiendo exactamente:'),
    writeln('      si.     <- el sintoma ESTA presente'),
    writeln('      no.     <- el sintoma NO esta presente'),
    writeln('      quizas. <- no esta seguro'),
    writeln('    (No olvide el punto "." al final de cada respuesta)'),
    nl,
    writeln('  ---- Preguntas --------------------------------'),
    nl,
    ask_prioritized_symptoms,
    nl,
    writeln('  ---- Analizando resultados... -----------------'),
    nl,
    findall(D-CF,
            (   regla(enfermedad(D), _, _, _, _),
                find_cf(enfermedad(D), CF),
                CF > 0.1
            ),
            Results),
    (   Results = []
    ->  writeln('+--------------------------------------------------+'),
        writeln('|  RESULTADO: Diagnostico no concluyente           |'),
        writeln('+--------------------------------------------------+'),
        writeln('|  No se encontraron diagnosticos con certeza > 10%|'),
        writeln('|  Posibles causas:                                |'),
        writeln('|    - Sintomas insuficientes o contradictorios    |'),
        writeln('|    - Combinacion no reconocida en la base        |'),
        writeln('|  Recomendacion: Consulte con un medico           |'),
        writeln('+--------------------------------------------------+'),
        nl
    ;   sort(2, @>=, Results, Sorted),
        writeln('+==================================================+'),
        writeln('|              DIAGNOSTICOS POSIBLES              |'),
        writeln('+==================================================+'),
        nl,
        mostrar_resultados(Paciente, Sorted)
    ).

% ------------------------------------------------------------
% start/0
%   Pantalla de bienvenida e inicio del menu interactivo.
% ------------------------------------------------------------
start :-
    nl,
    writeln('+==================================================+'),
    writeln('||                                              ||'),
    writeln('||   SISTEMA EXPERTO DE DIAGNOSTICO MEDICO     ||'),
    writeln('||   con Razonamiento Basado en Incertidumbre  ||'),
    writeln('||                                              ||'),
    writeln('+==================================================+'),
    nl,
    writeln('  Caracteristicas del sistema:'),
    writeln('    [*] Factores de certeza (modelo MYCIN)'),
    writeln('    [*] Sintomas positivos y negativos'),
    writeln('    [*] Priorizacion de preguntas por importancia'),
    writeln('    [*] Historial exportado a diagnosticos.txt'),
    writeln('    [*] Explicacion del razonamiento'),
    writeln('    [*] Comparacion entre enfermedades'),
    nl,
    writeln('  Enfermedades cubiertas:'),
    writeln('    Gripe | Neumonia | COVID-19'),
    writeln('    Angina | Bronquitis | Rinitis Alergica'),
    nl,
    writeln('  AVISO: Este sistema es educativo.'),
    writeln('         Siempre consulte con un medico profesional.'),
    nl,
    writeln('  Presione cualquier tecla para continuar...'),
    get_single_char(_),
    nl,
    show_menu.

% ------------------------------------------------------------
% restart/0
%   Inicia un diagnostico nuevo directamente.
% ------------------------------------------------------------
restart :-
    nl,
    write('  Nombre del paciente: '),
    read(Paciente),
    diagnose(Paciente).

% ------------------------------------------------------------
% show_history/0
%   Muestra el historial de diagnosticos de la sesion actual.
% ------------------------------------------------------------
show_history :-
    findall(P-D-CF, diagnosis_history(P, D, CF-_), History),
    nl,
    (   History = []
    ->  writeln('  [!] No hay diagnosticos en el historial de esta sesion.')
    ;   writeln('+--------------------------------------------------+'),
        writeln('|           HISTORIAL DE DIAGNOSTICOS              |'),
        writeln('+--------------------------------------------------+'),
        forall(
            member(P-D-CF, History),
            (   Pct is round(CF * 100),
                format('|  Paciente: ~w~n', [P]),
                format('|  Dx      : ~w  (~d%)~n', [D, Pct]),
                writeln('|  --')
            )
        ),
        writeln('+--------------------------------------------------+')
    ),
    nl.

% ------------------------------------------------------------
% explain_last_diagnosis/0
%   Explica el diagnostico con mayor CF del historial.
% ------------------------------------------------------------
explain_last_diagnosis :-
    findall(CF-D-P, diagnosis_history(P, D, CF-_), History),
    nl,
    (   History = []
    ->  writeln('  [!] No hay diagnosticos previos para explicar.')
    ;   sort(1, @>=, History, [MaxCF-D-P | _]),
        writeln('+--------------------------------------------------+'),
        writeln('|         EXPLICACION DEL ULTIMO DIAGNOSTICO       |'),
        writeln('+--------------------------------------------------+'),
        format('|  Paciente: ~w~n', [P]),
        explain_diagnosis(D, MaxCF, Explanation),
        writeln(Explanation),
        writeln('+--------------------------------------------------+')
    ),
    nl.

% ------------------------------------------------------------
% get_best_diagnosis(-Enfermedad, -CF)
%   Retorna la enfermedad con mayor CF en el estado actual.
% ------------------------------------------------------------
get_best_diagnosis(Disease, MaxCF) :-
    findall(CF-D,
            (   regla(enfermedad(D), _, _, _, _),
                find_cf(enfermedad(D), CF),
                CF > 0.2
            ),
            Results),
    Results \= [],
    sort(1, @>=, Results, [MaxCF-Disease | _]).

% ------------------------------------------------------------
% help/0
%   Muestra la ayuda del sistema.
% ------------------------------------------------------------
help :-
    nl,
    writeln('+==================================================+'),
    writeln('|              AYUDA DEL SISTEMA                  |'),
    writeln('+==================================================+'),
    writeln('|  Comandos disponibles en el interprete Prolog:  |'),
    writeln('|                                                  |'),
    writeln('|   start.                  Iniciar el sistema    |'),
    writeln('|   diagnose(Paciente).     Diagnostico directo   |'),
    writeln('|   restart.                Nuevo diagnostico      |'),
    writeln('|   show_history.           Ver historial          |'),
    writeln('|   explain_last_diagnosis. Explicar ultimo Dx     |'),
    writeln('|   compare_diseases(D1,D2). Comparar dos Dx      |'),
    writeln('|   run_tests.              Ejecutar pruebas       |'),
    writeln('|   help.                   Mostrar esta ayuda     |'),
    writeln('|   halt.                   Salir de Prolog        |'),
    writeln('|                                                  |'),
    writeln('|  Enfermedades validas para compare_diseases/2:  |'),
    writeln('|   gripe, neumonia, covid19,                      |'),
    writeln('|   angina, bronquitis, rinitis_alergica           |'),
    writeln('|                                                  |'),
    writeln('+==================================================+'),
    nl.

% ------------------------------------------------------------
% Iniciar automaticamente al cargar el archivo
% ------------------------------------------------------------
:- initialization(start, main).
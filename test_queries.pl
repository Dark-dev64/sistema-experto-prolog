% ============================================================
%   test_queries.pl
%   Pruebas Unitarias del Sistema Experto
%
%   Uso:
%     ?- [main].
%     ?- run_tests.
%     ?- test_explain.
%     ?- test_negativo.
% ============================================================

% ------------------------------------------------------------
% run_tests/0
%   Ejecuta una bateria de pruebas automaticas.
% ------------------------------------------------------------
run_tests :-
    nl,
    writeln('+==================================================+'),
    writeln('|           EJECUTANDO PRUEBAS DEL SISTEMA        |'),
    writeln('+==================================================+'),
    nl,

    % ----------------------------------------------------------
    test_header('Test 1: Gripe tipica (todos los sintomas presentes)'),
    retractall(fact(_, _)),
    assertz(fact(sintoma(fiebre),       1.0)),
    assertz(fact(sintoma(tos),          1.0)),
    assertz(fact(sintoma(dolor_cabeza), 1.0)),
    assertz(fact(sintoma(cansancio),    1.0)),
    assertz(fact(sintoma(perdida_olfato), 0.0)),  % negativo presente: penaliza
    find_cf(enfermedad(gripe), CF1),
    Pct1 is round(CF1 * 100),
    format('  CF calculado: ~d%~n', [Pct1]),
    ( Pct1 > 50
    -> writeln('  [OK] Test 1 APROBADO')
    ;  writeln('  [FAIL] Test 1 FALLIDO - esperaba > 50%')
    ),
    nl,

    % ----------------------------------------------------------
    test_header('Test 2: COVID-19 con sintomas caracteristicos'),
    retractall(fact(_, _)),
    assertz(fact(sintoma(fiebre),          1.0)),
    assertz(fact(sintoma(tos_seca),        1.0)),
    assertz(fact(sintoma(perdida_olfato),  1.0)),
    assertz(fact(sintoma(cansancio_extremo), 1.0)),
    find_cf(enfermedad(covid19), CF2),
    Pct2 is round(CF2 * 100),
    format('  CF calculado: ~d%~n', [Pct2]),
    ( Pct2 > 60
    -> writeln('  [OK] Test 2 APROBADO')
    ;  writeln('  [FAIL] Test 2 FALLIDO - esperaba > 60%')
    ),
    nl,

    % ----------------------------------------------------------
    test_header('Test 3: Neumonia completa'),
    retractall(fact(_, _)),
    assertz(fact(sintoma(fiebre_alta),         1.0)),
    assertz(fact(sintoma(tos_productiva),      1.0)),
    assertz(fact(sintoma(dolor_pecho),         1.0)),
    assertz(fact(sintoma(dificultad_respirar), 1.0)),
    find_cf(enfermedad(neumonia), CF3),
    Pct3 is round(CF3 * 100),
    format('  CF calculado: ~d%~n', [Pct3]),
    ( Pct3 > 50
    -> writeln('  [OK] Test 3 APROBADO')
    ;  writeln('  [FAIL] Test 3 FALLIDO - esperaba > 50%')
    ),
    nl,

    % ----------------------------------------------------------
    test_header('Test 4: Diagnostico diferencial (sintomas mixtos)'),
    retractall(fact(_, _)),
    assertz(fact(sintoma(fiebre),         1.0)),
    assertz(fact(sintoma(tos_productiva), 1.0)),
    assertz(fact(sintoma(dolor_pecho),    0.7)),
    assertz(fact(sintoma(cansancio),      0.8)),
    findall(D-CF,
            (   regla(enfermedad(D), _, _, _, _),
                find_cf(enfermedad(D), CF),
                CF > 0.05
            ),
            Results4),
    sort(2, @>=, Results4, Sorted4),
    writeln('  Posibles diagnosticos (CF > 5%):'),
    forall(member(D-CF, Sorted4),
           (Pct is round(CF*100), format('    ~w: ~d%~n', [D, Pct]))),
    ( Sorted4 \= []
    -> writeln('  [OK] Test 4 APROBADO - diagnostico diferencial funciona')
    ;  writeln('  [FAIL] Test 4 FALLIDO - no se encontraron diagnosticos')
    ),
    nl,

    % ----------------------------------------------------------
    test_header('Test 5: Rinitis alergica (sin fiebre)'),
    retractall(fact(_, _)),
    assertz(fact(sintoma(mocos),         1.0)),
    assertz(fact(sintoma(estornudos),    1.0)),
    assertz(fact(sintoma(picazon_ojos),  1.0)),
    assertz(fact(sintoma(fiebre),        0.0)),
    find_cf(enfermedad(rinitis_alergica), CF5),
    Pct5 is round(CF5 * 100),
    format('  CF calculado: ~d%~n', [Pct5]),
    ( Pct5 > 40
    -> writeln('  [OK] Test 5 APROBADO')
    ;  writeln('  [FAIL] Test 5 FALLIDO - esperaba > 40%')
    ),
    nl,

    % ----------------------------------------------------------
    test_header('Test 6: Sin sintomas - no debe diagnosticar'),
    retractall(fact(_, _)),
    (   find_cf(enfermedad(gripe), _)
    ->  writeln('  [FAIL] Test 6 FALLIDO - diagnostico sin sintomas')
    ;   writeln('  [OK] Test 6 APROBADO - sin sintomas, sin diagnostico')
    ),
    nl,

    writeln('+==================================================+'),
    writeln('|             PRUEBAS COMPLETADAS                 |'),
    writeln('+==================================================+'),
    nl.

% ------------------------------------------------------------
% test_explain/0
%   Prueba la explicacion de un diagnostico.
% ------------------------------------------------------------
test_explain :-
    nl,
    writeln('=== TEST DE EXPLICACION ==='),
    retractall(fact(_, _)),
    assertz(fact(sintoma(fiebre),       1.0)),
    assertz(fact(sintoma(tos),          1.0)),
    assertz(fact(sintoma(dolor_cabeza), 1.0)),
    assertz(fact(sintoma(cansancio),    1.0)),
    find_cf(enfermedad(gripe), CF),
    explain_diagnosis(gripe, CF, Explanation),
    nl,
    writeln(Explanation),
    nl.

% ------------------------------------------------------------
% test_negativo/0
%   Prueba que los sintomas negativos penalizan correctamente.
% ------------------------------------------------------------
test_negativo :-
    nl,
    writeln('=== TEST DE SINTOMAS NEGATIVOS ==='),
    nl,

    % Gripe SIN el sintoma negativo perdida_olfato
    retractall(fact(_, _)),
    assertz(fact(sintoma(fiebre),       1.0)),
    assertz(fact(sintoma(tos),          1.0)),
    assertz(fact(sintoma(dolor_cabeza), 1.0)),
    assertz(fact(sintoma(cansancio),    1.0)),
    find_cf(enfermedad(gripe), CF_sin),
    Pct_sin is round(CF_sin * 100),
    format('  Gripe SIN perdida_olfato: ~d%~n', [Pct_sin]),

    % Gripe CON el sintoma negativo perdida_olfato
    assertz(fact(sintoma(perdida_olfato), 1.0)),
    find_cf(enfermedad(gripe), CF_con),
    Pct_con is round(CF_con * 100),
    format('  Gripe CON perdida_olfato: ~d%~n', [Pct_con]),

    ( Pct_sin > Pct_con
    -> writeln('  [OK] Sintoma negativo penaliza correctamente')
    ;  writeln('  [FAIL] El sintoma negativo no esta penalizando')
    ),
    nl.

% ------------------------------------------------------------
% test_header(+Titulo)
%   Imprime un encabezado de seccion de prueba.
% ------------------------------------------------------------
test_header(Title) :-
    writeln('+--------------------------------------------------+'),
    format('|  ~w~n', [Title]),
    writeln('+--------------------------------------------------+').
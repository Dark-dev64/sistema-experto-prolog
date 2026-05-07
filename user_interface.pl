% ============================================================
%   user_interface.pl
%   Interfaz de Usuario - Menu, preguntas y visualizacion
% ============================================================

% ------------------------------------------------------------
% ask_symptom(+sintoma(Nombre))
%   Pregunta al usuario por un sintoma y almacena el CF.
%   Acepta: si. / no. / quizas.
% ------------------------------------------------------------
ask_symptom(sintoma(Symptom)) :-
    format('  > ~w? (si/no/quizas): ', [Symptom]),
    read(Resp),
    process_response(sintoma(Symptom), Resp).

process_response(Goal, si)     :- assertz(fact(Goal, 1.0)).
process_response(Goal, no)     :- assertz(fact(Goal, 0.0)).
process_response(Goal, quizas) :- assertz(fact(Goal, 0.5)).
process_response(Goal, _Other) :-
    writeln('    [!] Respuesta invalida. Use: si.  /  no.  /  quizas.'),
    ask_symptom(Goal).

% ------------------------------------------------------------
% ask_prioritized_symptoms/0
%   Pregunta los sintomas ordenados por peso (mayor primero).
% ------------------------------------------------------------
ask_prioritized_symptoms :-
    findall(W-S, symptom_weight(sintoma(S), W), Pairs),
    sort(1, @>=, Pairs, Sorted),
    ask_symptom_list(Sorted).

ask_symptom_list([]).
ask_symptom_list([_-S | Rest]) :-
    ( fact(sintoma(S), _) -> true ; ask_symptom(sintoma(S)) ),
    ask_symptom_list(Rest).

% ------------------------------------------------------------
% mostrar_resultados(+Paciente, +Lista)
%   Imprime los diagnosticos ordenados de mayor a menor CF.
% ------------------------------------------------------------
mostrar_resultados(_, []).
mostrar_resultados(Paciente, [Disease-CF | Rest]) :-
    Pct is round(CF * 100),
    writeln('+--------------------------------------------------+'),
    dar_recomendacion(Disease, Pct),
    writeln('+--------------------------------------------------+'),
    nl,
    ( Pct > 50 -> save_diagnosis(Paciente, Disease, CF) ; true ),
    mostrar_resultados(Paciente, Rest).

% ------------------------------------------------------------
% show_menu/0
%   Muestra el menu principal en ASCII y procesa la opcion.
% ------------------------------------------------------------
show_menu :-
    nl,
    writeln('+==================================================+'),
    writeln('|    SISTEMA EXPERTO DE DIAGNOSTICO MEDICO        |'),
    writeln('+==================================================+'),
    writeln('|                                                  |'),
    writeln('|   [1]  Realizar nuevo diagnostico                |'),
    writeln('|   [2]  Ver historial de diagnosticos             |'),
    writeln('|   [3]  Explicar ultimo diagnostico               |'),
    writeln('|   [4]  Comparar dos enfermedades                 |'),
    writeln('|   [5]  Ayuda / Comandos disponibles              |'),
    writeln('|   [6]  Salir                                     |'),
    writeln('|                                                  |'),
    writeln('+==================================================+'),
    nl,
    write('  Seleccione una opcion (1-6): '),
    read(Opcion),
    nl,
    handle_menu(Opcion).

% ------------------------------------------------------------
% handle_menu(+Opcion)
%   Ejecuta la accion correspondiente a cada opcion del menu.
% ------------------------------------------------------------

handle_menu(1) :-
    writeln('+--------------------------------------------------+'),
    write('|  Nombre del paciente: '),
    read(Paciente),
    writeln('+--------------------------------------------------+'),
    diagnose(Paciente),
    show_menu.

handle_menu(2) :-
    show_history,
    show_menu.

handle_menu(3) :-
    explain_last_diagnosis,
    show_menu.

handle_menu(4) :-
    menu_comparar,
    show_menu.

handle_menu(5) :-
    help,
    show_menu.

handle_menu(6) :-
    nl,
    writeln('+==================================================+'),
    writeln('|   Gracias por usar el sistema. Hasta pronto!    |'),
    writeln('+==================================================+'),
    nl,
    halt.

handle_menu(_) :-
    writeln('  [!] Opcion invalida. Seleccione un numero del 1 al 6.'),
    show_menu.

% ------------------------------------------------------------
% menu_comparar/0
%   Sub-menu para comparar dos enfermedades.
% ------------------------------------------------------------
menu_comparar :-
    nl,
    writeln('+--------------------------------------------------+'),
    writeln('|           ENFERMEDADES DISPONIBLES               |'),
    writeln('+--------------------------------------------------+'),
    writeln('|   [1]  gripe              [4]  angina            |'),
    writeln('|   [2]  neumonia           [5]  bronquitis        |'),
    writeln('|   [3]  covid19            [6]  rinitis_alergica  |'),
    writeln('+--------------------------------------------------+'),
    write('  Primera enfermedad (1-6): '),
    read(N1),
    write('  Segunda enfermedad (1-6): '),
    read(N2),
    nl,
    (   integer(N1), integer(N2),
        N1 >= 1, N1 =< 6,
        N2 >= 1, N2 =< 6
    ->  convertir_numero_enfermedad(N1, D1),
        convertir_numero_enfermedad(N2, D2),
        compare_diseases(D1, D2)
    ;   writeln('  [!] Numeros invalidos. Ingrese valores entre 1 y 6.')
    ).

% Mapeo numero -> nombre de enfermedad
convertir_numero_enfermedad(1, gripe).
convertir_numero_enfermedad(2, neumonia).
convertir_numero_enfermedad(3, covid19).
convertir_numero_enfermedad(4, angina).
convertir_numero_enfermedad(5, bronquitis).
convertir_numero_enfermedad(6, rinitis_alergica).

% ------------------------------------------------------------
% compare_diseases(+Enfermedad1, +Enfermedad2)
%   Compara el CF actual de dos enfermedades.
% ------------------------------------------------------------
compare_diseases(D1, D2) :-
    writeln('+--------------------------------------------------+'),
    writeln('|           COMPARACION DE ENFERMEDADES            |'),
    writeln('+--------------------------------------------------+'),
    print_disease_cf(D1),
    print_disease_cf(D2),
    writeln('+--------------------------------------------------+'),
    writeln('  Nota: realice primero un diagnostico (opcion 1)'),
    writeln('        para obtener porcentajes sobre un paciente.'),
    nl.

print_disease_cf(Disease) :-
    (   find_cf(enfermedad(Disease), CF)
    ->  Pct is round(CF * 100),
        format('|  ~w~t~30|: ~d% de certeza~n', [Disease, Pct])
    ;   format('|  ~w~t~30|: sin datos suficientes~n', [Disease])
    ).
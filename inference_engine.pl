% ============================================================
%   inference_engine.pl
%   Motor de Inferencia - Modelo de Factores de Certeza (MYCIN)
% ============================================================

% ------------------------------------------------------------
% find_cf(+Goal, -CF)
%   Obtiene el factor de certeza de un Goal.
%   1) Si es un hecho directo, usa su CF almacenado.
%   2) Si hay una regla aplicable, calcula CF combinando premisas.
% ------------------------------------------------------------
find_cf(Goal, CF) :-
    fact(Goal, CF), !.

find_cf(Goal, CF) :-
    regla(Goal, PosPremises, NegPremises, CF_rule, Weight),
    combine_positive_premises(PosPremises, CF_pos),
    CF_pos > 0.0,                          % al menos algo de evidencia positiva
    combine_negative_premises(NegPremises, CF_neg),
    CF_combined is CF_pos * (1.0 - CF_neg),
    CF is CF_combined * CF_rule * Weight,
    CF > 0.0.

% ------------------------------------------------------------
% combine_positive_premises(+Lista, -CF)
%   CF = minimo de los CF individuales (AND logico suave).
%   Si un sintoma no se encontro, contribuye con 0.0.
% ------------------------------------------------------------
combine_positive_premises([], 1.0).
combine_positive_premises([Premise | Rest], CF) :-
    ( find_cf(Premise, CF1) -> true ; CF1 = 0.0 ),
    combine_positive_premises(Rest, CF2),
    CF is min(CF1, CF2).

% ------------------------------------------------------------
% combine_negative_premises(+Lista, -CF)
%   CF = maximo de los CF de sintomas que NO deben estar.
%   Si un sintoma negativo ESTA presente, penaliza el diagnostico.
% ------------------------------------------------------------
combine_negative_premises([], 0.0).
combine_negative_premises([Premise | Rest], CF) :-
    ( find_cf(Premise, CF1) -> true ; CF1 = 0.0 ),
    combine_negative_premises(Rest, CF2),
    CF is max(CF1, CF2).
% Load with:  swipl prolog/main.pl     then:  ?- run_all.
:- encoding(utf8).
:- consult(data).
:- consult(rules).

cq(1, "Apa saja komponen gado-gado?",
   K, has_component(gado_gado, K)).
cq(2, "Bahan apa saja yang terdapat dalam saus kacang?",
   I, contains_ingredient(saus_kacang, I)).
cq(3, "Alergen apa yang dimiliki Budi?",
   A, allergic_to(budi, A)).
cq(4, "Apakah gado-gado tidak aman bagi Ani?",
   S-I-A, (status(gado_gado, ani, S), unsafe_because(gado_gado, ani, _, I, A))).
cq(5, "Hidangan apa saja yang tidak aman bagi Budi?",
   D, status(D, budi, tidak_aman)).
cq(6, "Apakah gado-gado aman bagi Citra?",
   S, status(gado_gado, citra, S)).
cq(7, "Apakah soto ayam aman bagi Citra?",
   S, status(soto_ayam, citra, S)).
cq(8, "Hidangan apa saja yang statusnya belum dapat dipastikan (untuk Citra)?",
   D, status(D, citra, belum_diketahui)).

run(N) :-
    cq(N, Question, Template, Goal),
    findall(Template, Goal, Answers),
    format("CQ~w: ~s~n     ~w~n", [N, Question, Answers]).

run_all :-
    forall(between(1, 8, N), run(N)).

explain(D, C) :-
    status(D, C, S),
    format("~w - ~w: ~w~n", [D, C, S]),
    forall(unsafe_because(D, C, K, I, A),
           format("     ~w -> ~w -> ~w~n", [K, I, A])),
    forall(( has_component(D, K), incomplete_component(K) ),
           format("     ~w: incomplete~n", [K])).

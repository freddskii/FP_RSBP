% Run with:  swipl -g run_tests -t halt prolog/tests.pl
:- use_module(library(plunit)).
:- consult(main).

:- begin_tests(competency_questions).

test(cq1, set(K == [sayuran_rebus, pelengkap_gado_gado, saus_kacang])) :-
    has_component(gado_gado, K).
test(cq2, set(I == [kacang_tanah, gula_merah, cabai, bawang_putih, garam])) :-
    contains_ingredient(saus_kacang, I).
test(cq3, set(A == [alergen_telur])) :-
    allergic_to(budi, A).
test(cq4, all(S == [tidak_aman])) :-
    status(gado_gado, ani, S).
test(cq5, set(D == [gado_gado, nasi_goreng, soto_ayam, mi_goreng, pempek])) :-
    status(D, budi, tidak_aman).
test(cq6, all(S == [aman])) :-
    status(gado_gado, citra, S).
test(cq7, all(S == [belum_diketahui])) :-
    status(soto_ayam, citra, S).
test(cq8, set(D == [soto_ayam, ayam_goreng_tepung, es_campur])) :-
    status(D, citra, belum_diketahui).
test(unsafe_beats_incomplete, all(S == [tidak_aman])) :-
    status(soto_ayam, budi, S).
test(new_customer_hana, all(S == [tidak_aman])) :-
    status(gado_gado, hana, S).
test(one_status_per_pair) :-
    forall(( dish(D), customer(C) ),
           ( findall(S, status(D, C, S), L), length(L, 1) )).

test(reaches_recursive, [nondet]) :-
    reaches(gado_gado, alergen_kacang_tanah).
test(dish_allergen, set(A == [alergen_kacang_tanah, alergen_kedelai, alergen_telur])) :-
    dish_allergen(gado_gado, A).
test(reaches_matches_unsafe_for) :-
    forall(( dish(D), customer(C) ),
           (   unsafe_for(D, C)
           ->  once(( dish_allergen(D, A), allergic_to(C, A) ))
           ;   \+ ( dish_allergen(D, A), allergic_to(C, A) )
           )).
test(incomplete_component, set(K == [sambal_rumahan, tepung_bumbu_instan, topping_rumahan])) :-
    incomplete_component(K).
test(multi_allergy, set(C == [gina, indra, joko, kartika])) :-
    multi_allergy(C).
test(safe_menu_citra, true(M == [gado_gado, nasi_goreng, sate_ayam, mi_goreng, ketoprak, pempek, sup_ayam])) :-
    safe_menu(citra, M).

:- end_tests(competency_questions).

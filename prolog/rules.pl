% Inference rules (hand-written). Facts come from data.pl.

:- discontiguous allergen/1, ingredient/1, component/1, dish/1, customer/1, nama/2.

% unsafe_because(Dish, Customer, Component, Ingredient, Allergen)
unsafe_because(D, C, K, I, A) :-
    has_component(D, K),
    contains_ingredient(K, I),
    contains_allergen(I, A),
    allergic_to(C, A).

unsafe_for(D, C) :-
    dish(D), customer(C),
    once(unsafe_because(D, C, _, _, _)).

% A dish has incomplete data if any component is not recorded as complete.
incomplete(D) :-
    dish(D),
    once(( has_component(D, K), \+ komposisi_lengkap(K, true) )).

% status(Dish, Customer, Status): exactly one status per pair.
status(D, C, Status) :-
    dish(D), customer(C),
    (   unsafe_for(D, C) -> S = tidak_aman
    ;   incomplete(D)    -> S = belum_diketahui
    ;   S = aman
    ),
    Status = S.

edge(X, Y) :- has_component(X, Y).
edge(X, Y) :- contains_ingredient(X, Y).
edge(X, Y) :- contains_allergen(X, Y).

reaches(X, Y) :-
    edge(X, Y).
reaches(X, Y) :-
    edge(X, Z),
    reaches(Z, Y).

dish_ingredient(D, I) :-
    has_component(D, K),
    contains_ingredient(K, I).

dish_allergen(D, A) :-
    dish(D), allergen(A),
    once(reaches(D, A)).

incomplete_component(K) :-
    component(K),
    \+ komposisi_lengkap(K, true).

multi_allergy(C) :-
    customer(C),
    aggregate_all(count, allergic_to(C, _), N),
    N >= 2.

safe_menu(C, Menu) :-
    customer(C),
    findall(D, status(D, C, aman), Menu).

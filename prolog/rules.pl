% to find out why dish D is unsafe for customer C
unsafe_because(D, C, K, I, A) :- %(Dish, Customer, Component, Ingredient, Allergen)
    has_component(D, K),
    contains_ingredient(K, I),
    contains_allergen(I, A),
    allergic_to(C, A).

% true if dish D has at least one allergen of customer C
unsafe_for(D, C) :-
    dish(D), customer(C),
    once(unsafe_because(D, C, _, _, _)).

% dish have incomplete data if any component is not recorded as complete
incomplete(D) :-
    dish(D),
    once(( has_component(D, K), \+ komposisi_lengkap(K, true) )).

% status(Dish, Customer, Status): exactly one status per pair
status(D, C, Status) :-
    dish(D), customer(C),
    (   unsafe_for(D, C) -> S = tidak_aman
    ;   incomplete(D)    -> S = belum_diketahui
    ;   S = aman
    ),
    Status = S.

% direct link: dish->component, component->ingredient, or ingredient->allergen
edge(X, Y) :- has_component(X, Y).
edge(X, Y) :- contains_ingredient(X, Y).
edge(X, Y) :- contains_allergen(X, Y).

% recursive: X leads to Y through one or more direct links
reaches(X, Y) :-
    edge(X, Y).
reaches(X, Y) :-
    edge(X, Z),
    reaches(Z, Y).

% ingredient I is used in dish D
dish_ingredient(D, I) :-
    has_component(D, K),
    contains_ingredient(K, I).

% dish D contains allergen A
dish_allergen(D, A) :-
    dish(D), allergen(A),
    once(reaches(D, A)).

% component K is not recorded as complete
incomplete_component(K) :-
    component(K),
    \+ komposisi_lengkap(K, true).

% for customer C who have two or more allergies
multi_allergy(C) :-
    customer(C),
    aggregate_all(count, allergic_to(C, _), N),
    N >= 2.

% menu = list of dishes that are safe for customer C
safe_menu(C, Menu) :-
    customer(C),
    findall(D, status(D, C, aman), Menu).

% =============================================================================
% INTERFACE UTILISATEUR - VERSION FINALE
% =============================================================================

:- [moteur_inference].

% Point d'entree principal
demarrer :-
    banniere,
    menu_principal.

% Afficher la banniere
banniere :-
    nl,
    write('========================================================'), nl,
    write('                                                        '), nl,
    write('   SYSTEME EXPERT DE DIAGNOSTIC RESEAU                 '), nl,
    write('                                                        '), nl,
    write('   Version 1.0 - GINF3                                 '), nl,
    write('   Ingenierie de la Connaissance                       '), nl,
    write('                                                        '), nl,
    write('========================================================'), nl,
    nl.

% Menu principal
menu_principal :-
    write('--- MENU PRINCIPAL ---'), nl,
    write('1. Lancer un diagnostic'), nl,
    write('2. Afficher les symptomes possibles'), nl,
    write('3. Afficher les tests disponibles'), nl,
    write('4. A propos'), nl,
    write('5. Quitter'), nl, nl,
    write('Votre choix : '),
    lire_nombre(Choix),
    traiter_choix(Choix).

% Traiter le choix de l'utilisateur
traiter_choix(1) :-
    nl,
    lancer_diagnostic,
    nl,
    write('Appuyez sur Entree pour continuer...'), nl,
    skip_line,
    menu_principal.

traiter_choix(2) :-
    nl,
    afficher_symptomes,
    nl,
    write('Appuyez sur Entree pour continuer...'), nl,
    skip_line,
    menu_principal.

traiter_choix(3) :-
    nl,
    afficher_tests,
    nl,
    write('Appuyez sur Entree pour continuer...'), nl,
    skip_line,
    menu_principal.

traiter_choix(4) :-
    nl,
    a_propos,
    nl,
    write('Appuyez sur Entree pour continuer...'), nl,
    skip_line,
    menu_principal.

traiter_choix(5) :-
    nl,
    write('Merci d avoir utilise le systeme expert !'), nl,
    write('Au revoir !'), nl,
    halt.

traiter_choix(_) :-
    nl,
    write('Choix invalide. Veuillez reessayer.'), nl, nl,
    menu_principal.

% Afficher les symptomes possibles
afficher_symptomes :-
    write('=== SYMPTOMES RECONNUS PAR LE SYSTEME ==='), nl, nl,
    symptome_possible(S),
    write('- '), write(S), nl,
    fail.
afficher_symptomes.

% Afficher les tests disponibles
afficher_tests :-
    write('=== TESTS DISPONIBLES ==='), nl, nl,
    test_disponible(T),
    write('- '), write(T), nl,
    fail.
afficher_tests.

% A propos
a_propos :-
    write('=== A PROPOS ==='), nl, nl,
    write('Ce systeme expert a ete developpe dans le cadre du module'), nl,
    write('Ingenierie de la Connaissance (GINF3).'), nl, nl,
    write('Il permet de diagnostiquer les problemes reseau courants'), nl,
    write('et propose des solutions adaptees.'), nl, nl,
    write('Domaine : Informatique / Reseaux'), nl,
    write('Langage : SWI-Prolog'), nl,
    write('Annee : 2025'), nl.

% Helper pour skip line
skip_line :- 
    get_char(C),
    (C = '\n' -> true ; skip_line).

% Lire un nombre sans periode
lire_nombre(N) :-
    read_line_to_codes(user_input, Codes),
    (Codes = [] -> lire_nombre(N) ; atom_codes(Atom, Codes), atom_number(Atom, N)).
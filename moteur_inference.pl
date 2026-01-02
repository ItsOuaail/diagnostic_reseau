% =============================================================================
% MOTEUR D'INFERENCE - Chainage Arriere
% =============================================================================

:- [base_connaissances].

% Lire un nombre sans periode
lire_nombre(N) :-
    read_line_to_codes(user_input, Codes),
    (Codes = [] -> lire_nombre(N) ; atom_codes(Atom, Codes), atom_number(Atom, N)).

% -----------------------------------------------------------------------------
% Moteur d'inference principal
% -----------------------------------------------------------------------------

% Lancer le diagnostic
lancer_diagnostic :-
    effacer_faits,
    write('=== SYSTEME DE DIAGNOSTIC RESEAU ==='), nl, nl,
    choisir_symptome,
    nl,
    write('--- Analyse en cours ---'), nl,
    trouver_diagnostic.

% Choisir le symptome principal
choisir_symptome :-
    write('Quel est le probleme principal ?'), nl,
    write('1. Pas d acces Internet'), nl,
    write('2. Internet lent'), nl,
    write('3. Connexion instable'), nl,
    write('4. Page web non trouvee'), nl,
    write('5. Erreur DNS'), nl,
    write('Votre choix (1-5) : '),
    lire_nombre(Choix),
    symptome_de_choix(Choix, Symptome),
    assert(symptome_actuel(Symptome)),
    nl.

symptome_de_choix(1, pas_internet).
symptome_de_choix(2, internet_lent).
symptome_de_choix(3, connexion_instable).
symptome_de_choix(4, page_non_trouvee).
symptome_de_choix(5, erreur_dns).
symptome_de_choix(_, pas_internet) :- 
    write('Choix invalide, symptome par defaut : pas d internet'), nl.

% Trouver le diagnostic
trouver_diagnostic :-
    collecter_informations,
    diagnostic(Type, Description, Solutions),
    !,  % Coupe pour prendre le premier diagnostic trouve
    nl,
    write('=== DIAGNOSTIC ==='), nl,
    write('Type: '), write(Type), nl,
    write('Description: '), write(Description), nl, nl,
    write('=== SOLUTIONS RECOMMANDEES ==='), nl,
    afficher_solutions(Solutions, 1),
    nl.

trouver_diagnostic :-
    write('Aucun diagnostic trouve avec les informations actuelles.'), nl,
    write('Veuillez consulter un technicien.'), nl.

% Collecter les informations necessaires selon le symptome
collecter_informations :-
    symptome_actuel(Symptome),
    collecter_par_symptome(Symptome).

% Collecte pour "pas d'internet"
collecter_par_symptome(pas_internet) :-
    write('La LED de votre carte reseau est-elle allumee ? (oui/non) : '),
    lire_mot(Rep1),
    assert(led_carte_reseau(Rep1)),
    write('Pouvez-vous faire un ping vers la passerelle ? (ok/echec) : '),
    lire_mot(Rep2),
    assert(ping_gateway(Rep2)),
    write('Pouvez-vous faire un ping vers 8.8.8.8 ? (ok/echec) : '),
    lire_mot(Rep3),
    assert(ping_internet(Rep3)),
    write('Pouvez-vous faire un ping vers 1.1.1.1 ? (ok/echec) : '),
    lire_mot(Rep4),
    assert(ping_ip_publique(Rep4)),
    write('Pouvez-vous faire un ping vers google.com ? (ok/echec) : '),
    lire_mot(Rep5),
    assert(ping_domaine(Rep5)),
    write('Quelle est votre adresse IP ? (normal/169/aucune) : '),
    lire_mot(Rep6),
    assert(adresse_ip(Rep6)),
    write('Les LED du modem sont elles normales ? (ok/probleme) : '),
    lire_mot(Rep7),
    assert(modem_led(Rep7)),
    write('Le pare-feu est-il actif ? (actif/inactif) : '),
    lire_mot(Rep8),
    assert(pare_feu(Rep8)),
    write('Une application specifique est bloquee ? (oui/non) : '),
    lire_mot(Rep9),
    assert(application_bloquee(Rep9)).

% Collecte pour "internet lent"
collecter_par_symptome(internet_lent) :-
    write('Resultat du test de vitesse ? (rapide/normal/lent) : '),
    lire_mot(Rep1),
    assert(test_vitesse(Rep1)),
    write('Combien d appareils connectes au reseau ? (1-5/plus_de_5) : '),
    lire_mot(Rep2),
    (Rep2 = plus_de_5 -> assert(nb_appareils_connectes(10)) ; assert(nb_appareils_connectes(3))),
    write('Y a-t-il des processus suspects ? (oui/non) : '),
    lire_mot(Rep3),
    assert(processus_suspect(Rep3)),
    write('L utilisation CPU est-elle elevee ? (eleve/normal) : '),
    lire_mot(Rep4),
    assert(cpu_usage(Rep4)).

% Collecte pour "connexion instable"
collecter_par_symptome(connexion_instable) :-
    write('Type de connexion ? (wifi/ethernet) : '),
    lire_mot(Rep1),
    assert(type_connexion(Rep1)),
    write('Qualite du signal WiFi ? (fort/moyen/faible) : '),
    lire_mot(Rep2),
    assert(signal_wifi(Rep2)).

% Collecte pour "page non trouvee"
collecter_par_symptome(page_non_trouvee) :-
    write('Pouvez-vous faire un ping vers 1.1.1.1 ? (ok/echec) : '),
    lire_mot(Rep1),
    assert(ping_ip_publique(Rep1)),
    write('Cache navigateur plein ? (oui/non) : '),
    lire_mot(Rep2),
    (Rep2 = oui -> assert(cache_browser(plein)) ; assert(cache_browser(vide))).

% Collecte pour "erreur DNS"
collecter_par_symptome(erreur_dns) :-
    write('Pouvez-vous faire un ping vers une IP (ex: 8.8.8.8) ? (ok/echec) : '),
    lire_mot(Rep1),
    assert(ping_internet(Rep1)).

% Lire un mot (oui, non, ok, echec, etc) sans periode
lire_mot(Mot) :-
    read_line_to_codes(user_input, Codes),
    (Codes = [] -> lire_mot(Mot) ; atom_codes(Mot, Codes)).


% Afficher les solutions numerotees
afficher_solutions([], _).
afficher_solutions([Solution|Reste], N) :-
    write(N), write('. '), write(Solution), nl,
    N1 is N + 1,
    afficher_solutions(Reste, N1).

% =============================================================================
% BASE DE CONNAISSANCES - Systeme de Diagnostic Reseau
% =============================================================================

% -----------------------------------------------------------------------------
% FAITS : Symptomes possibles
% -----------------------------------------------------------------------------
symptome_possible(pas_internet).
symptome_possible(internet_lent).
symptome_possible(connexion_instable).
symptome_possible(page_non_trouvee).
symptome_possible(erreur_dns).
symptome_possible(deconnexions_frequentes).

% -----------------------------------------------------------------------------
% FAITS : Composants reseau
% -----------------------------------------------------------------------------
composant(carte_reseau).
composant(cable_ethernet).
composant(routeur).
composant(modem).
composant(point_acces_wifi).

% -----------------------------------------------------------------------------
% FAITS : Tests disponibles
% -----------------------------------------------------------------------------
test_disponible(verifier_cable).
test_disponible(verifier_led).
test_disponible(ping_gateway).
test_disponible(ping_internet).
test_disponible(test_dns).
test_disponible(verifier_ip).
test_disponible(test_vitesse).

% -----------------------------------------------------------------------------
% REGLES : Diagnostics
% -----------------------------------------------------------------------------

% Regle 1 : Cable debranche ou defectueux
diagnostic(cable_probleme, 
    'Le cable reseau est debranche ou defectueux',
    ['Verifier que le cable est bien branche',
     'Tester avec un autre cable',
     'Verifier les LED de la carte reseau']) :-
    symptome_actuel(pas_internet),
    led_carte_reseau(non).

% Regle 2 : Probleme de routeur
diagnostic(routeur_probleme,
    'Le routeur ne repond pas',
    ['Redemarrer le routeur (debrancher 30 secondes)',
     'Verifier les LED du routeur',
     'Verifier la connexion entre modem et routeur']) :-
    symptome_actuel(pas_internet),
    led_carte_reseau(oui),
    ping_gateway(echec).

% Regle 3 : Probleme DHCP
diagnostic(probleme_dhcp,
    'Le serveur DHCP n attribue pas d adresse IP',
    ['Renouveler l adresse IP : ipconfig /renew (Windows)',
     'Configurer une IP statique temporairement',
     'Redemarrer le routeur']) :-
    symptome_actuel(pas_internet),
    adresse_ip(Type),
    (Type = aucune ; Type = 169).

% Regle 4 : Probleme DNS
diagnostic(probleme_dns,
    'Le serveur DNS ne resout pas les noms de domaine',
    ['Changer les DNS pour Google DNS (8.8.8.8 et 8.8.4.4)',
     'Vider le cache DNS : ipconfig /flushdns (Windows)',
     'Redemarrer la connexion reseau']) :-
    symptome_actuel(pas_internet),
    ping_ip_publique(ok),
    ping_domaine(echec).

% Regle 5 : Probleme FAI
diagnostic(probleme_fai,
    'Le fournisseur d acces Internet a un probleme',
    ['Verifier le statut du FAI sur leur site web (via mobile)',
     'Appeler le support technique du FAI',
     'Verifier si les voisins ont le meme probleme',
     'Attendre la resolution du probleme']) :-
    symptome_actuel(pas_internet),
    ping_gateway(ok),
    ping_internet(echec),
    modem_led(probleme).

% Regle 6 : Pare-feu bloquant
diagnostic(parefeu_bloquant,
    'Le pare-feu bloque la connexion',
    ['Desactiver temporairement le pare-feu pour tester',
     'Ajouter des exceptions pour les applications necessaires',
     'Verifier les regles du pare-feu',
     'Reinitialiser le pare-feu aux parametres par defaut']) :-
    symptome_actuel(pas_internet),
    ping_gateway(ok),
    ping_internet(ok),
    pare_feu(actif),
    application_bloquee(oui).

% Regle 7 : Signal WiFi faible
diagnostic(signal_wifi_faible,
    'Le signal WiFi est trop faible',
    ['Se rapprocher du point d acces WiFi',
     'Eliminer les obstacles entre vous et le routeur',
     'Changer le canal WiFi (moins congestionne)',
     'Utiliser un repeteur WiFi ou CPL',
     'Passer en connexion filaire']) :-
    symptome_actuel(connexion_instable),
    type_connexion(wifi),
    signal_wifi(faible).

% Regle 8 : Bande passante saturee
diagnostic(bande_passante_saturee,
    'La bande passante est saturee',
    ['Limiter les telechargements en cours',
     'Fermer les applications gourmandes (streaming, torrent)',
     'Verifier les appareils connectes au reseau',
     'Activer la QoS sur le routeur']) :-
    symptome_actuel(internet_lent),
    test_vitesse(lent),
    nb_appareils_connectes(N),
    N > 5.

% Regle 9 : Malware/Virus
diagnostic(malware_present,
    'Un malware ralentit la connexion',
    ['Executer une analyse antivirus complete',
     'Utiliser Malwarebytes ou equivalent',
     'Verifier les processus suspects (Gestionnaire des taches)',
     'Desinstaller les programmes suspects recents']) :-
    symptome_actuel(internet_lent),
    processus_suspect(oui),
    cpu_usage(eleve).

% Regle 10 : Cache DNS corrompu
diagnostic(cache_dns_corrompu,
    'Le cache DNS est corrompu',
    ['Windows: ipconfig /flushdns',
     'Linux: sudo systemd-resolve --flush-caches',
     'Mac: sudo dscacheutil -flushcache',
     'Redemarrer le navigateur']) :-
    symptome_actuel(page_non_trouvee),
    ping_ip_publique(ok),
    cache_browser(plein).

% -----------------------------------------------------------------------------
% BASE DE FAITS DYNAMIQUES (modifiable pendant l execution)
% -----------------------------------------------------------------------------
:- dynamic symptome_actuel/1.
:- dynamic led_carte_reseau/1.
:- dynamic ping_gateway/1.
:- dynamic ping_internet/1.
:- dynamic ping_ip_publique/1.
:- dynamic ping_domaine/1.
:- dynamic adresse_ip/1.
:- dynamic type_connexion/1.
:- dynamic signal_wifi/1.
:- dynamic modem_led/1.
:- dynamic pare_feu/1.
:- dynamic test_vitesse/1.
:- dynamic nb_appareils_connectes/1.
:- dynamic processus_suspect/1.
:- dynamic cpu_usage/1.
:- dynamic cache_browser/1.
:- dynamic application_bloquee/1.

% -----------------------------------------------------------------------------
% Utilitaires
% -----------------------------------------------------------------------------

% Effacer tous les faits temporaires
effacer_faits :-
    retractall(symptome_actuel(_)),
    retractall(led_carte_reseau(_)),
    retractall(ping_gateway(_)),
    retractall(ping_internet(_)),
    retractall(ping_ip_publique(_)),
    retractall(ping_domaine(_)),
    retractall(adresse_ip(_)),
    retractall(type_connexion(_)),
    retractall(signal_wifi(_)),
    retractall(modem_led(_)),
    retractall(pare_feu(_)),
    retractall(test_vitesse(_)),
    retractall(nb_appareils_connectes(_)),
    retractall(processus_suspect(_)),
    retractall(cpu_usage(_)),
    retractall(cache_browser(_)),
    retractall(application_bloquee(_)).
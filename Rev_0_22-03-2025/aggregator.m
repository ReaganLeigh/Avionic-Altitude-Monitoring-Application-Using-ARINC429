function aggregator(desired_altitude, taux_input, angle_input, current_altitude, engine_power)
% AGGREGATOR - Module d'agrégation.
%
% Prend les données du panneau de contrôle, encode en mots ARINC429, les envoie
% au calculateur, reçoit les mots de réponse, les décode et affiche les résultats.
%
% Entrées :
%   desired_altitude : altitude désirée (en pieds)
%   taux_input       : taux de montée fourni (m/min) (ou 0 si non fourni)
%   angle_input      : angle d'attaque fourni (degrés) (ou 0 si non fourni)
%   current_altitude : altitude actuelle (en pieds)
%   engine_power     : puissance du moteur (en %)
%
% Exemple d'utilisation :
%   aggregator(15000, 0, 0, 0, 80);

    % Encodage des données du panneau de contrôle
    % Pour l'altitude, on encode avec un état "CHANGEMENT_ALT" pour signaler la demande
    word_alt_in   = encodeAlt_Arinc429(desired_altitude, "CHANGEMENT_ALT");
    word_taux_in  = encodeTaux_Arinc429(taux_input);
    word_alpha_in = encodeAlpha_Arinc429(angle_input);
    
    % Transmission au module Calculateur (communication ARINC429 simulée)
    [word_alt_out, word_taux_out, word_alpha_out] = calculator_comm(word_alt_in, word_taux_in, word_alpha_in, current_altitude, engine_power);
    
    % Décodage des mots reçus pour obtenir les résultats
    decoded_alt   = decodeAlt_Arinc429(word_alt_out);
    decoded_taux  = decodeTaux_Arinc429(word_taux_out);
    decoded_alpha = decodeAlpha_Arinc429(word_alpha_out);
    
    % Affichage des résultats
    fprintf('Nouvelle altitude : %f pieds\n', decoded_alt.value);
    fprintf('Taux de montée   : %f m/min\n', decoded_taux);
    fprintf('Angle d''attaque  : %f degrés\n', decoded_alpha);
    fprintf('État du système  : %s\n', decoded_alt.plane_state);
end

function [word_alt_out, word_taux_out, word_alpha_out] = calculator_comm(word_alt_in, word_taux_in, word_alpha_in, current_altitude, engine_power)
% CALCULATOR_COMM - Reçoit des mots ARINC429, décode, calcule et ré-encode les résultats.
%
% Entrées :
%   word_alt_in   : mot ARINC429 contenant l'altitude désirée et l'état (demande)
%   word_taux_in  : mot ARINC429 contenant le taux de montée fourni (peut être 0)
%   word_alpha_in : mot ARINC429 contenant l'angle d'attaque fourni (peut être 0)
%   current_altitude : altitude actuelle (en pieds)
%   engine_power  : puissance du moteur (en %)
%
% Sorties :
%   word_alt_out   : mot ARINC429 encodant la nouvelle altitude et l'état
%   word_taux_out  : mot ARINC429 encodant le taux de montée calculé
%   word_alpha_out : mot ARINC429 encodant l'angle d'attaque calculé

    % Décodage des mots d'entrée
    decoded_alt_in   = decodeAlt_Arinc429(word_alt_in);
    decoded_taux_in  = decodeTaux_Arinc429(word_taux_in);
    decoded_alpha_in = decodeAlpha_Arinc429(word_alpha_in);
    
    desired_altitude = decoded_alt_in.value;
    % Si aucun taux ou angle n'est fourni, on utilise 0 pour forcer le calcul automatique.
    if isempty(decoded_taux_in)
        taux_input = 0;
    else
        taux_input = decoded_taux_in;
    end
    if isempty(decoded_alpha_in)
        angle_input = 0;
    else
        angle_input = decoded_alpha_in;
    end
    
    % Calcul des nouvelles valeurs via le module calculateur
    [new_altitude, climb_rate, attack_angle, state] = calculateur(desired_altitude, taux_input, angle_input, current_altitude, engine_power);
    
    % Ré-encodage des résultats en mots ARINC429
    word_alt_out   = encodeAlt_Arinc429(new_altitude, state);
    word_taux_out  = encodeTaux_Arinc429(climb_rate);
    word_alpha_out = encodeAlpha_Arinc429(attack_angle);
end

function valeur_decodee = decode_ARINC429(trame_entree)
% DECODE_ARINC429 - Décode une trame ARINC 429 en fonction de son label.
%
% Entrée :
%   trame_entree     : Trame ARINC 429 à décoder (uint32)
%
% Sortie :
%   valeur_decodee   : Valeur décodée selon le label de la trame,
%                      ou chaîne vide ("") si la parité est invalide.
%
% Labels reconnus :
%   001 (0x80) - Altitude (en pieds)
%   002 (0x40) - Taux de montée/descente (en m/min)
%   003 (0xC0) - Angle d'attaque (en degrés)

    % Définition des labels ARINC (valeurs sur 8 bits à droite)
    label_altitude = 0b10000000;    % Label 001 - Altitude
    label_taux     = 0b01000000;    % Label 002 - Taux
    label_AOA      = 0b11000000;    % Label 003 - Angle d'attaque

    %% Vérification de la parité
    % Compter le nombre de bits à 1 dans la trame (parité impaire attendue)
    nb_bits_1 = sum(dec2bin(trame_entree, 32) == '1');
    if mod(nb_bits_1, 2) == 0  % Parité paire → trame invalide
        valeur_decodee = "";
        return
    end

    %% Extraction du label (8 bits de poids faible)
    masque_label = uint32(255);  % 0xFF
    label = bitand(trame_entree, masque_label);

    %% Appel à la fonction de décodage appropriée
    if label == label_altitude
        valeur_decodee = decodeAlt_Arinc429(trame_entree);
    elseif label == label_taux
        valeur_decodee = decodeTaux_Arinc429(trame_entree);
    elseif label == label_AOA
        valeur_decodee = decodeAlpha_Arinc429(trame_entree);
    else
        valeur_decodee = "";  % Label non reconnu
    end
end

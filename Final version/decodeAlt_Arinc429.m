function alt_decodee = decodeAlt_Arinc429(trame_arinc)
% DECODEALT_ARINC429 - Décode un mot ARINC 429 représentant l'altitude.
%
% Entrée :
%   trame_arinc        : Mot ARINC 429 de 32 bits (uint32)
%
% Sortie :
%   altitude_decodee   : Structure contenant :
%       - value        : Altitude en pieds (double)
%       - plane_state  : État de l’avion (string : "AU_SOL", "CHANGEMENT_ALT", "VOL_CROISIÈRE" ou "CHUTE_LIBRE")
%
% Encodage :
%   - Bits 13 à 28 (16 bits) : Altitude selon un schéma pondéré personnalisé
%   - Bits 11 à 12 (2 bits)  : État de l’avion :
%       00 → AU_SOL
%       01 → CHANGEMENT_ALT
%       10 → VOL_CROISIÈRE
%       11 → CHUTE_LIBRE

    %% Extraction de l’état de l’avion
    decalage_etat = 11;
    masque_etat = bitshift(uint32(3), decalage_etat);  % masque 2 bits
    valeur_etat = bitshift(bitand(trame_arinc, masque_etat), -decalage_etat);

    switch valeur_etat
        case 0
            etat_str = "AU_SOL";
        case 1
            etat_str = "CHANGEMENT_ALT";
        case 2
            etat_str = "VOL_CROISIÈRE";
        otherwise
            etat_str = "CHUTE_LIBRE";
    end

    %% Extraction des données d’altitude
    decalage_alt = 13;
    masque_alt = bitshift(uint32(2^16 - 1), decalage_alt);
    donnees_alt = bitshift(bitand(trame_arinc, masque_alt), -decalage_alt);

    chaine_binaire = dec2bin(donnees_alt, 16);

    poids_bits = [20000, 10000, 5000, 2500, 1250, 625, 312.5, 156.25, ...
                  78.125, 39.0625, 19.53125, 9.765625, 4.8828125, ...
                  2.44140625, 1.220703125, 0.610351];

    alt = 0;
    for i = 1:16
        if chaine_binaire(i) == '1'
            alt = alt + poids_bits(i);
        end
    end

    %% Construction de la sortie
    alt_decodee = struct( ...
        'value', alt, ...
        'plane_state', etat_str ...
    );
end

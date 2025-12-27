function alt_arinc429 = encodeAlt_Arinc429(alt, etat)
% ENCODEALT_ARINC429 - Encode l'altitude et l'état de l'avion dans un mot ARINC 429 de 32 bits.
%
% Cette fonction convertit l'altitude et l'état de l'avion en un mot ARINC 429 de 32 bits.
% L'altitude est encodée à l'aide d'un ensemble de poids binaires et l'état de l'avion
% est représenté par des valeurs codées dans les bits 11 et 12.
%
% Entrées :
%   alt         : Altitude en pieds (peut être négative, encodée en complément à deux)
%   etat        : État de l’avion sous forme de chaîne de caractères. 
%                 Les valeurs possibles sont : "CHANGEMENT_ALT", "VOL_CROISIERE", "CHUTE_LIBRE".
%                 Par défaut, l'état "AU_SOL" est utilisé.
%
% Sortie :
%   alt_arinc429 : Mot ARINC 429 codé (uint32) comprenant l'altitude, l'état de l'avion,
%                  et un bit de parité.

    %% Initialisation des constantes
    alt_pos     = 13;          % Position des bits pour l'altitude (13-28)
    parity_pos  = 31;          % Position du bit de parité (bit 31)
    ssm_pos     = 29;          % Position des bits pour le SSM (bits 29-30)
    sdi_pos     = 8;           % Position des bits pour le SDI (bit 8)

    alt_arinc429 = uint32(0);      % Initialisation du mot ARINC 429 à 0
    label        = uint32(0b10000000);  % Label 001 (octal)

    %% Encodage des bits SSM et SDI
    ssm = uint32(0b11);      % SSM = 11 (normal)
    sdi = uint32(0b01);      % SDI = 01 (Moteur 1)

    alt_arinc429 = bitor(alt_arinc429, bitshift(ssm, ssm_pos)); % Application du SSM
    alt_arinc429 = bitor(alt_arinc429, bitshift(sdi, sdi_pos)); % Application du SDI
    alt_arinc429 = bitor(alt_arinc429, label); % Application du label

    %% Encodage de l'altitude (bits 13-28) avec des poids personnalisés
    % Poids utilisés pour encoder l'altitude avec une résolution de 16 bits
    bit_val = [20000, 10000, 5000, 2500, 1250, 625, 312.5, 156.25, ...
                   78.125, 39.0625, 19.53125, 9.765625, 4.8828125, 2.44140625, ...
                   1.220703125, 0.610351];  % Poids pour chaque bit

    arr  = [];
    reste = abs(alt);  % Utilisation de la valeur absolue pour le calcul

    % Encodage de l'altitude en utilisant les poids binaires
    for i = 1:length(bit_val)
        if reste >= bit_val(i)
            arr = [arr, 1];
            reste = reste - bit_val(i);
        else
            arr = [arr, 0];
        end
    end

    % Conversion du vecteur de bits en une chaîne binaire continue
    str     = sprintf('%d', arr);
    dec     = bin2dec(str);  % Conversion de la chaîne binaire en entier
    data    = uint32(dec);

    % Si l'altitude est négative, appliquer le complément à deux
    if alt < 0
        data = bitcmp(data, 16) + 1;  % Complément à deux sur 16 bits
    end

    % Application de l'altitude encodée dans le mot ARINC 429
    alt_arinc429 = bitor(alt_arinc429, bitshift(data, alt_pos));

    %% Encodage de l'état de l'avion (bits 11-12)
    etat_pos    = 11;  % Position des bits pour l'état de l'avion
    etat_avion  = uint32(0);  % Valeur par défaut : "AU_SOL"

    % Détermination de la valeur d'état de l'avion en fonction de l'entrée
    if strcmp(etat, "CHANGEMENT_ALT")
        etat_avion = uint32(1);
    elseif strcmp(etat, "VOL_CROISIERE")
        etat_avion = uint32(2);
    elseif strcmp(etat, "CHUTE_LIBRE")
        etat_avion = uint32(3);
    end

    % Application de l'état de l'avion dans le mot ARINC 429
    alt_arinc429 = bitor(alt_arinc429, bitshift(etat_avion, etat_pos));

    %% Parité impaire (bit 31)
    nb_bits_1 = sum(dec2bin(alt_arinc429, 32) == '1');  % Comptage des bits à 1
    if mod(nb_bits_1, 2) == 0
        % Si le nombre de bits à 1 est pair, on ajoute un bit de parité à 1
        alt_arinc429 = bitor(alt_arinc429, bitshift(uint32(1), parity_pos));
    end
end

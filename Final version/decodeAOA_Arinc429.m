function AOA_deg = decodeAOA_Arinc429(trame_arinc)
% DECODEAOA_ARINC429 - Décode un mot ARINC 429 représentant l'angle d'attaque.
%
% Entrée :
%   trame_arinc   : Mot ARINC 429 de 32 bits (uint32)
%
% Sortie :
%   angle_deg     : Angle d'attaque en degrés, avec une décimale
%
% Format BCD utilisé :
%   - Dizaines  : bits 28 à 26 (3 bits)
%   - Unités    : bits 25 à 22 (4 bits)
%   - Dixièmes  : bits 21 à 18 (4 bits)
%
% Signification des bits SSM (bits 30-29) :
%   - Si SSM == 3 (11 en binaire), l’angle est négatif.
%   - Autres cas : angle considéré positif.
%
% Plage typique attendue : de -16.0 à +16.0 degrés.

    %% Extraction des chiffres BCD
    dizaine = bitshift(bitand(trame_arinc, bitshift(uint32(7), 26)), -26);   % 3 bits
    unite   = bitshift(bitand(trame_arinc, bitshift(uint32(15), 22)), -22);  % 4 bits
    dixieme = bitshift(bitand(trame_arinc, bitshift(uint32(15), 18)), -18);  % 4 bits

    %% Calcul de l’angle
    AOA = double(dizaine) * 10 + ...
                double(unite) + ...
                double(dixieme) / 10;

    %% Vérification du signe via SSM (bits 30-29)
    masque_ssm = bitshift(uint32(3), 29);  % 0b11 << 29
    valeur_ssm = bitshift(bitand(trame_arinc, masque_ssm), -29);

    if valeur_ssm == 3  % SSM = '11' → angle négatif
        AOA = -AOA;
    end

    %% Sortie
    AOA_deg = AOA;
end

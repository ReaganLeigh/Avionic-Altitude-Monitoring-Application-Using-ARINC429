function taux_m_min = decodeTaux_Arinc429(trame_arinc)
% DECODETAUX_ARINC429 - Décode un mot ARINC 429 représentant un taux de montée/descente.
%
% Entrée :
%   trame_arinc   : Mot ARINC 429 de 32 bits (uint32)
%
% Sortie :
%   taux_m_min    : Taux de montée ou descente (en mètres par minute, avec un chiffre après la virgule)
%
% Format BCD utilisé :
%   - Centaines : bits 29 à 26 (4 bits)
%   - Dizaines  : bits 25 à 22 (4 bits)
%   - Unités    : bits 21 à 18 (4 bits)
%   - Dixièmes  : bits 17 à 14 (4 bits)
%
% Signification des bits SSM (bits 31-30) :
%   - Si SSM == 3 (11 en binaire), le taux est négatif.
%   - Autres cas : taux considéré positif.

    %% Extraction des chiffres BCD à partir des bits
    centaine = bitshift(bitand(trame_arinc, bitshift(uint32(15), 26)), -26);
    dizaine  = bitshift(bitand(trame_arinc, bitshift(uint32(15), 22)), -22);
    unite    = bitshift(bitand(trame_arinc, bitshift(uint32(15), 18)), -18);
    dixieme  = bitshift(bitand(trame_arinc, bitshift(uint32(15), 14)), -14);

    %% Construction de la valeur numérique (double précision)
    taux = double(centaine) * 100 + ...
               double(dizaine)  * 10 + ...
               double(unite)    + ...
               double(dixieme)  / 10;

    %% Vérification du signe via SSM (bits 31-30)
    masque_ssm = bitshift(uint32(3), 30);  % 0b11 << 30
    valeur_ssm = bitshift(bitand(trame_arinc, masque_ssm), -30);

    if valeur_ssm == 3  % SSM = '11' → valeur négative
        taux = -1600 - (-taux);  % Décalage spécial à appliquer pour avoir la bonne valeur de taux négative.
    end

    %% Sortie finale
    taux_m_min = taux;
end

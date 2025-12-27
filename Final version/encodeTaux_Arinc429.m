function taux_arinc429 = encodeTaux_Arinc429(taux)
% ENCODETAUX_ARINC429 - Encode un taux vertical (ft/min) sous forme d’un mot ARINC429 de 32 bits.
%
% Syntaxe :
%   taux_arinc429 = encodeTaux_Arinc429(taux_dec)
%
% Entrée :
%   taux_dec - Taux de montée ou de descente (en pieds par minute), valeur décimale pouvant être négative.
%
% Sortie :
%   taux_arinc429 - Mot ARINC429 encodé (uint32) contenant le label, SDI, SSM, les composantes du taux et la parité.

    taux_arinc429   = uint32(0);
    label           = 0b01000000; % Label 002

    parity_pos  = 31;
    ssm         = 0b00;
    ssm_pos     = 29;

    sdi         = 0b01; % Moteur 1
    sdi_pos     = 8;

    % Déterminer le SSM selon le signe du taux
    if taux < 0 
        ssm = 0b11;
    end

    % Insertion du SSM
    ssm_decalle     = bitshift(uint32(ssm), ssm_pos);
    taux_arinc429   = bitor(taux_arinc429, ssm_decalle);

    % Insertion du SDI
    sdi_decalle     = bitshift(uint32(sdi), sdi_pos);
    taux_arinc429   = bitor(taux_arinc429, sdi_decalle);

    % Insertion du label
    taux_arinc429   = bitor(taux_arinc429, uint32(label));

    %% Encodage du taux (centaines, dizaines, unités, dixièmes)
    centaine_pos    = 26; % bits 29 à 27
    dizaine_pos     = 22;  % bits 26 à 23
    unite_pos       = 18;    % bits 22 à 19
    dixieme_pos     = 14;  % bits 18 à 15
    % SPARE : bits 12 et 11 (non utilisés ici)

    % Extraire la centaine
    centaine            = floor(taux / 100);
    centaine_bin        = dec2bin(centaine, 4);
    centaine_dec        = uint32(bin2dec(centaine_bin));
    centaine_decallee   = bitshift(centaine_dec, centaine_pos);
    taux_arinc429       = bitor(taux_arinc429, centaine_decallee);

    % Extraire la dizaine
    diff_centaine       = mod(taux, 100);
    dizaine             = floor(diff_centaine / 10);
    dizaine_bin         = dec2bin(dizaine, 4);
    dizaine_dec         = uint32(bin2dec(dizaine_bin));
    dizaine_decallee    = bitshift(dizaine_dec, dizaine_pos);
    taux_arinc429       = bitor(taux_arinc429, dizaine_decallee);

    % Extraire l'unité
    unite               = floor(mod(diff_centaine, 10));
    unite_bin           = dec2bin(unite, 4);
    unite_dec           = uint32(bin2dec(unite_bin));
    unite_decallee      = bitshift(unite_dec, unite_pos);
    taux_arinc429       = bitor(taux_arinc429, unite_decallee);

    % Extraire le dixième
    diff_unite          = mod(diff_centaine, 1) * 10;
    dixieme             = floor(diff_unite);
    dixieme_bin         = dec2bin(dixieme, 4);
    dixieme_dec         = uint32(bin2dec(dixieme_bin));
    dixieme_decallee    = bitshift(dixieme_dec, dixieme_pos);
    taux_arinc429       = bitor(taux_arinc429, dixieme_decallee);

    % Calcul de la parité (doit être impaire)
    nb_bits_1 = sum(dec2bin(taux_arinc429, 32) == '1');
    parity = 0;
    if mod(nb_bits_1, 2) == 0
        parity              = 1;
        parity_decallee     = bitshift(parity, parity_pos);
        taux_arinc429       = bitor(taux_arinc429, parity_decallee);
    end
end

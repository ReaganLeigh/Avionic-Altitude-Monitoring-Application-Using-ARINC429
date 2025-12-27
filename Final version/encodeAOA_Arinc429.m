function AOA_arinc429 = encodeAOA_Arinc429(aoa)
% ENCODEALPHA_ARINC429 - Encode l’angle d’attaque en un mot ARINC 429 de 32 bits.
%
% Entrée :
%   angle_dec        : Angle d’attaque (en degrés, valeur décimale entre -16 et +16 environ)
%
% Sortie :
%   AOA_arinc429     : Mot ARINC 429 codé (uint32)
%
% Encodage :
%   - Chiffres en BCD :
%       * Dizaines : bits 29 à 27 (3 bits)
%       * Unités   : bits 26 à 23 (4 bits)
%       * Dixième  : bits 22 à 19 (4 bits)
%   - Bits SDI (8-9) = 01 (Moteur 1)
%   - Label (bits 1-8) = 003 octal (11000000 binaire)
%   - SSM (bits 30-29) = 11 si angle < 0, sinon 00
%   - Bit de parité (bit 32) : parité impaire

    %% Initialisation
    abs_aoa = abs(aoa);
    AOA_arinc429 = uint32(0);

    %% Définition du label et des constantes de position
    label           = uint32(0b11000000);  % Label 003 (octal)
    parity_pos      = 31;                  % Bit de parité (bit 32 en ARINC, mais indexé à 31 ici)
    ssm             = uint32(0b00);        % Default: positif
    ssm_pos         = 29;
    sdi             = uint32(0b01);        % Moteur 1
    sdi_pos         = 8;

    %% Déterminer le signe et ajuster le SSM
    if aoa < 0
        ssm = uint32(0b11);
    end

    %% Insertion des champs SSM, SDI, Label
    AOA_arinc429 = bitor(AOA_arinc429, bitshift(ssm, ssm_pos));
    AOA_arinc429 = bitor(AOA_arinc429, bitshift(sdi, sdi_pos));
    AOA_arinc429 = bitor(AOA_arinc429, label);

    %% Conversion BCD
    dizaine_pos     = 26;  % 3 bits
    unites_pos      = 22;  % 4 bits
    decimales_pos   = 18;  % 4 bits

    dizaine     = floor(abs_aoa / 10);
    unites      = mod(floor(abs_aoa), 10);
    decimales   = round((abs_aoa - floor(abs_aoa)) * 10);

    dizaine_bcd     = uint32(bin2dec(dec2bin(dizaine, 3)));
    unites_bcd      = uint32(bin2dec(dec2bin(unites, 4)));
    decimales_bcd   = uint32(bin2dec(dec2bin(decimales, 4)));

    AOA_arinc429 = bitor(AOA_arinc429, bitshift(dizaine_bcd, dizaine_pos));
    AOA_arinc429 = bitor(AOA_arinc429, bitshift(unites_bcd, unites_pos));
    AOA_arinc429 = bitor(AOA_arinc429, bitshift(decimales_bcd, decimales_pos));

    %% Calcul et insertion de la parité impaire
    nb_bits_1 = sum(dec2bin(AOA_arinc429, 32) == '1');
    if mod(nb_bits_1, 2) == 0
        AOA_arinc429 = bitor(AOA_arinc429, bitshift(uint32(1), parity_pos));
    end
end

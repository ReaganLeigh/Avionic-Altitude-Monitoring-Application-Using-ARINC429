 function taux_arinc429 = encodeTaux_Arinc429(taux_dec)

taux_arinc429 = uint32(0);
label = 0b01000000; % label 002

parity_bit_pos = 31;
ssm_bits = 0b00;
ssm_bit_min = 29;

sdi_bits = 0b01; % Moteur 1
sdi_bit_min = 8;

if taux_dec < 0 
    ssm_bits = 0b11;
end

% Setting SSM
ssm_shifted = bitshift(uint32(ssm_bits), ssm_bit_min);
taux_arinc429 = bitor(taux_arinc429, ssm_shifted);

% Setting SDI
sdi_shifted = bitshift(uint32(sdi_bits), sdi_bit_min);
taux_arinc429 = bitor(taux_arinc429, sdi_shifted);

% Setting label
taux_arinc429 = bitor(taux_arinc429, uint32(label));

%% Encoder les données
centaine_bit_min = 26; % bits 29 à 27
dizaine_bit_min = 22; % bits 26 à 23
unite_bit_min = 18; % bits 22 à 19
dixieme_bit_min = 14; % bits 18 à 15
% SPARE: bits 12 et 11

% Extraire la centaine
centaine = floor(taux_dec / 100);
centaine_binaire = dec2bin(centaine, 4);
centaine_dec = uint32(bin2dec(centaine_binaire));
centaine_shifted = bitshift(centaine_dec, centaine_bit_min);
taux_arinc429 = bitor(taux_arinc429, centaine_shifted);

% Extraire la dizaine
reste_centaine = mod(taux_dec, 100);
dizaine = floor(reste_centaine / 10);
dizaine_binaire = dec2bin(dizaine, 4);
dizaine_dec = uint32(bin2dec(dizaine_binaire));
dizaine_shifted = bitshift(dizaine_dec, dizaine_bit_min);
taux_arinc429 = bitor(taux_arinc429, dizaine_shifted);

% Extraire l'unité
unite = floor(mod(reste_centaine, 10));
unite_binaire = dec2bin(unite, 4);
unite_dec = uint32(bin2dec(unite_binaire));
unite_shifted = bitshift(unite_dec, unite_bit_min);
taux_arinc429 = bitor(taux_arinc429, unite_shifted);

% Extraire le dixième
reste_unite = mod(reste_centaine, 1) * 10;
dixieme = floor(reste_unite);
dixieme_binaire = dec2bin(dixieme, 4);
dixieme_dec = uint32(bin2dec(dixieme_binaire));
dixieme_shifted = bitshift(dixieme_dec, dixieme_bit_min);
taux_arinc429 = bitor(taux_arinc429, dixieme_shifted);

% Compter le nombre de "1"
nb_1 = sum(dec2bin(taux_arinc429, 32) == '1');
parity = 0;

% Nombre total de bits à 1 doit être impair
if mod(nb_1, 2) == 0 % pair
    parity = 1;
    parity_shifted = bitshift(parity, parity_bit_pos);
    taux_arinc429 = bitor(taux_arinc429, parity_shifted);
end



end
function decoded_value = decode_Arinc429(to_decode)

alt_label = 0b10000000; % label 001
taux_label = 0b01000000; % label 002
alpha_label = 0b11000000; % label 003

%% Test parity first
% Compter le nombre de "1"
nb_1 = sum(dec2bin(to_decode, 32) == '1');

if mod(nb_1, 2) == 0 % pair
    decoded_value = "";
    return
end

%% Extract label
mask = uint32(255); 
label = bitand(to_decode, mask);

%% Send to decode function
if label==alt_label
    decoded_value = decodeAlt_Arinc429(to_decode);
elseif label==taux_label
    decoded_value = decodeTaux_Arinc429(to_decode);
elseif label==alpha_label
    decoded_value = decodeAlpha_Arinc429(to_decode);
end

end
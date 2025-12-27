function alt_arinc429 = encodeAlt_Arinc429(altitude, etat_avion)
% ENCODEALT_ARINC429 - Encode altitude and plane state into a 32-bit ARINC429 word.
%
% Inputs:
%   altitude   - Altitude in feet.
%   etat_avion - Plane state string: "CHANGEMENT_ALT" or "VOL_CROISIÈRE" (default "AU_SOL").
%
% Output:
%   alt_arinc429 - Encoded 32-bit ARINC429 word.

    % Constants
    alt_bit_min = 13;
    parity_bit_pos = 31;
    ssm_bit_min = 29;
    sdi_bit_min = 8;
    
    % Initialize word to 0
    alt_arinc429 = uint32(0);
    label = 0b10000000;  % Label 001

    % Set SSM (Status Sub-Message) and SDI (Source/Destination Identifier)
    ssm_bits = uint32(0b11);  % NORM
    sdi_bits = uint32(0b01);  % Moteur 1
    
    ssm_shifted = bitshift(ssm_bits, ssm_bit_min);
    sdi_shifted = bitshift(sdi_bits, sdi_bit_min);
    alt_arinc429 = bitor(alt_arinc429, ssm_shifted);
    alt_arinc429 = bitor(alt_arinc429, sdi_shifted);
    
    % Set label
    alt_arinc429 = bitor(alt_arinc429, uint32(label));
    
    %% Encode altitude data using custom weights for 16 bits (bits 13 to 28)
    bit_weights = [20000, 10000, 5000, 2500, 1250, 625, 312.5, 156.25, ...
                   78.125, 39.0625, 19.53125, 9.765625, 4.8828125, 2.44140625, 1.220703125, 0.610351];
    bits = [];  % start empty so that exactly 16 bits are produced
    reste = altitude;
    for i = 1:length(bit_weights)
        weight = bit_weights(i);
        if reste > weight
            bits = [bits, 1];
            reste = reste - weight;
        else
            bits = [bits, 0];
        end
    end
    % Convert bit vector to a continuous binary string without spaces
    binaryStr = sprintf('%d', bits);
    decimalValue = bin2dec(binaryStr);
    data = uint32(decimalValue);
    
    % If altitude is negative, compute two's complement
    if altitude < 0
        toggledValue = bitxor(data, uint32(4294967295));
        data = toggledValue + 1;
    end
    
    % Shift altitude data to correct position and OR it into the word
    data_shifted = bitshift(data, alt_bit_min);
    alt_arinc429 = bitor(alt_arinc429, data_shifted);
    
    %% Encode plane state in bits 11 and 12
    etat_avion_bit_min = 11;
    etat_avion_bits = uint32(0);  % default: "AU_SOL"
    if strcmp(etat_avion, "CHANGEMENT_ALT")
        etat_avion_bits = uint32(1);
    elseif strcmp(etat_avion, "VOL_CROISIERE")
        etat_avion_bits = uint32(2);
    end
    etat_avion_shifted = bitshift(etat_avion_bits, etat_avion_bit_min);
    alt_arinc429 = bitor(alt_arinc429, etat_avion_shifted);
    
    %% Set parity bit for odd parity
    nb_1 = sum(dec2bin(alt_arinc429, 32) == '1');
    if mod(nb_1, 2) == 0
        parity = uint32(1);
        parity_shifted = bitshift(parity, parity_bit_pos);
        alt_arinc429 = bitor(alt_arinc429, parity_shifted);
    end
end

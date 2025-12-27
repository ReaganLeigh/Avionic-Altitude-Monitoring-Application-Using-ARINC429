function decoded_alt = decodeAlt_Arinc429(word)
% decodeAlt_Arinc429 decodes an ARINC429 word containing altitude data.
% The altitude is encoded on bits 13 to 28 using a custom weighted scheme.
% The plane state is encoded on bits 11-12.
%
% Input:
%   word - a uint32 ARINC429 word.
%
% Output:
%   decoded_alt - a structure with fields:
%       value: decoded altitude (in feet)
%       plane_state: string ("AU_SOL", "CHANGEMENT_ALT", or "VOL_CROISIÈRE")

    %--- Extract plane state (bits 11-12) ---
    plane_state_shift = 11;
    etat_mask = bitshift(uint32(3), plane_state_shift);  % mask for 2 bits
    etat_val = bitand(word, etat_mask);
    etat_val = bitshift(etat_val, -plane_state_shift);
    if etat_val == 0
        state_str = "AU_SOL";
    elseif etat_val == 1
        state_str = "CHANGEMENT_ALT";
    elseif etat_val == 2
        state_str = "VOL_CROISIÈRE";
    else
        state_str = "INCONNU";
    end

    %--- Extract altitude data (bits 13 to 28, 16 bits) ---
    alt_data_shift = 13;
    alt_mask = bitshift(uint32(2^16 - 1), alt_data_shift);
    alt_data = bitand(word, alt_mask);
    alt_data = bitshift(alt_data, -alt_data_shift);
    
    % Convert the 16-bit value to a binary string
    alt_bin_str = dec2bin(alt_data, 16);
    
    % Define the weight array used during encoding
    bit_weights = [20000, 10000, 5000, 2500, 1250, 625, 312.5, 156.25, ...
                   78.125, 39.0625, 19.53125, 9.765625, 4.8828125, 2.44140625, 1.220703125, 0.610351];
    altitude_val = 0;
    for i = 1:16
        if alt_bin_str(i) == '1'
            altitude_val = altitude_val + bit_weights(i);
        end
    end

    decoded_alt = struct('value', altitude_val, 'plane_state', state_str);
end

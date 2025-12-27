function angle = decodeAlpha_Arinc429(word)
% decodeAlpha_Arinc429 decodes an ARINC429 word containing the angle of attack.
% The angle is encoded in BCD:
%   - Tens digit: bits 29 to 27 (3 bits)
%   - Units digit: bits 26 to 23 (4 bits)
%   - Tenth digit: bits 22 to 19 (4 bits)
% The SSM (bits 29-30) indicates the sign: if SSM == 3, the angle is negative.
%
% Input:
%   word - a uint32 ARINC429 word.
%
% Output:
%   angle - decoded angle of attack (in degrees, with one decimal place)

    % Extract BCD digits:
    dizaine = bitshift(bitand(word, bitshift(uint32(7), 26)), -26); % 3 bits for tens
    unite   = bitshift(bitand(word, bitshift(uint32(15), 22)), -22);
    dixieme = bitshift(bitand(word, bitshift(uint32(15), 18)), -18);
    
    angle_val = double(dizaine)*10 + double(unite) + double(dixieme)/10;
    
    % Check SSM for sign (bits 29-30)
    ssm_mask = bitshift(uint32(3), 29);
    ssm_val = bitand(word, ssm_mask);
    ssm_val = bitshift(ssm_val, -29);
    if ssm_val == 3
        angle_val = -angle_val;
    end
    
    angle = angle_val;
end

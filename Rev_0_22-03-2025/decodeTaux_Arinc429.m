function taux = decodeTaux_Arinc429(word)
% decodeTaux_Arinc429 decodes an ARINC429 word containing the climb rate.
% The rate is encoded in BCD:
%   - Hundreds digit: bits 29 to 27 (4 bits)
%   - Tens digit: bits 26 to 23 (4 bits)
%   - Units digit: bits 22 to 19 (4 bits)
%   - Tenth digit: bits 18 to 15 (4 bits)
% The SSM (bits 29-30) indicates the sign: if SSM == 3, the rate is negative.
%
% Input:
%   word - a uint32 ARINC429 word.
%
% Output:
%   taux - decoded climb rate (m/min, with one decimal place)

    % Extract BCD digits:
    centaine = bitshift(bitand(word, bitshift(uint32(15), 26)), -26);
    dizaine   = bitshift(bitand(word, bitshift(uint32(15), 22)), -22);
    unite     = bitshift(bitand(word, bitshift(uint32(15), 18)), -18);
    dixieme   = bitshift(bitand(word, bitshift(uint32(15), 14)), -14);
    
    taux_val = double(centaine)*100 + double(dizaine)*10 + double(unite) + double(dixieme)/10;
    
    % Check SSM for sign (SSM in bits 29-30)
    ssm_mask = bitshift(uint32(3), 29);
    ssm_val = bitand(word, ssm_mask);
    ssm_val = bitshift(ssm_val, -29);
    if ssm_val == 3
        taux_val = -taux_val;
    end
    
    taux = taux_val;
end

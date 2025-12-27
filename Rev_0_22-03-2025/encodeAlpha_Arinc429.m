function alpha_arinc429 = encodeAlpha_Arinc429(angle_dec)
% ENCODEALPHA_ARINC429 encodes the angle of attack into a 32-bit ARINC word.
% The angle is encoded in BCD:
%   - Tens digit: bits 29-27 (3 bits)
%   - Units digit: bits 26-23 (4 bits)
%   - Tenth digit: bits 22-19 (4 bits)
% The SSM (bits 29-30) indicates the sign (if angle_dec < 0, SSM is 0b11).
%
% Input:
%   angle_dec - angle of attack in degrees (should be within ±16).
%
% Output:
%   alpha_arinc429 - the encoded 32-bit ARINC word.

    abs_angle = abs(angle_dec);
    
    alpha_arinc429 = uint32(0);
    label = uint32(0b11000000); % label 003
    parity_bit_pos = 31;
    ssm_bits = uint32(0b00);
    ssm_bit_min = 29;
    sdi_bits = uint32(0b01); % Moteur 1
    sdi_bit_min = 8;
    
    if angle_dec < 0
        ssm_bits = uint32(0b11);
    end
    
    % Set SSM, SDI, and label
    alpha_arinc429 = bitor(alpha_arinc429, bitshift(ssm_bits, ssm_bit_min));
    alpha_arinc429 = bitor(alpha_arinc429, bitshift(sdi_bits, sdi_bit_min));
    alpha_arinc429 = bitor(alpha_arinc429, label);
    
    % Define bit positions for BCD digits:
    tens_bit_min = 26;    % 3 bits for tens (should be 0 or 1)
    units_bit_min = 22;   % 4 bits for units (0-9)
    tenth_bit_min = 18;   % 4 bits for the tenths digit (0-9)
    
    % Calculate BCD digits from the absolute angle value
    tens = floor(abs_angle/10);
    units = mod(floor(abs_angle), 10);
    tenth = round((abs_angle - floor(abs_angle)) * 10);
    
    tens_bcd = uint32(bin2dec(dec2bin(tens, 3)));
    units_bcd = uint32(bin2dec(dec2bin(units, 4)));
    tenth_bcd = uint32(bin2dec(dec2bin(tenth, 4)));
    
    alpha_arinc429 = bitor(alpha_arinc429, bitshift(tens_bcd, tens_bit_min));
    alpha_arinc429 = bitor(alpha_arinc429, bitshift(units_bcd, units_bit_min));
    alpha_arinc429 = bitor(alpha_arinc429, bitshift(tenth_bcd, tenth_bit_min));
    
    % Set odd parity
    nb_1 = sum(dec2bin(alpha_arinc429, 32) == '1');
    if mod(nb_1, 2) == 0
        alpha_arinc429 = bitor(alpha_arinc429, bitshift(uint32(1), parity_bit_pos));
    end
end

function [new_altitude, climb_rate, attack_angle, state] = calculateur(desired_altitude, taux_input, angle_input, current_altitude, engine_power)
% CALCULATEUR - Calcule les paramètres de régulation de l'altitude.
%
% Entrées :
%   desired_altitude : altitude désirée (en pieds)
%   taux_input       : taux de montée fourni (m/min); si 0, calcul automatique
%   angle_input      : angle d'attaque fourni (degrés); si 0, calcul automatique
%   current_altitude : altitude actuelle (en pieds)
%   engine_power     : puissance du moteur (en %)
%
% Sorties :
%   new_altitude : altitude mise à jour (en pieds)
%   climb_rate   : taux de montée calculé (m/min)
%   attack_angle : angle d'attaque calculé (degrés)
%   state        : état du système ("AU_SOL", "CHANGEMENT_ALT", "VOL_CROISIÈRE")

    altitude_max = 40000;
    seuil_proximite = 50;  % Threshold for reaching desired altitude (in feet)
    gain = 0.1;
    max_rate = 800;
    dt = 1;

    % Determine initial state based on current altitude:
    if current_altitude == 0
        if desired_altitude > 0
            state = "CHANGEMENT_ALT";
        else
            state = "AU_SOL";
        end
    else
        state = "CHANGEMENT_ALT";
    end

    % If explicit rates/angles provided, use them
    if (numel(taux_input)==1 && numel(angle_input)==1) && (taux_input ~= 0) && (angle_input ~= 0)
        climb_rate = taux_input;
        attack_angle = angle_input;
    else
        % Automatic calculation based on error in altitude
        error_alt = desired_altitude - current_altitude;
        climb_rate = gain * error_alt;
        if abs(climb_rate) > max_rate
            climb_rate = sign(climb_rate) * max_rate;
        end
        base_angle = 5; % Base angle in degrees
        attack_angle = base_angle + (engine_power / 100) * 10;
        if error_alt < 0
            attack_angle = -attack_angle;
        end
    end

    % Update altitude
    new_altitude = current_altitude + climb_rate * dt;
    
    % Check if the new altitude is close enough to the desired altitude
    if abs(desired_altitude - new_altitude) < seuil_proximite
        state = "VOL_CROISIERE";
        climb_rate = 0;
        attack_angle = 0;  % Reset angle of attack to 0 for level flight
    end
    % Recalculate state based on new_altitude
    if new_altitude <= 0
        new_altitude = 0;
        state = "AU_SOL";
        climb_rate = 0;
    elseif (abs(new_altitude - desired_altitude) < seuil_proximite) || (new_altitude >= altitude_max)
        new_altitude = min(new_altitude, altitude_max);
        state = "VOL_CROISIERE";
        climb_rate = 0;
    else
        state = "CHANGEMENT_ALT";
    end
end

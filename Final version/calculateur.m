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
%   state        : état du système ("AU_SOL", "CHANGEMENT_ALT", "VOL_CROISIÈRE", "CHUTE_LIBRE")

    % Paramètres du système
    altitude_max = 40000; 
    seuil_proximite = 50;   % Seuil d'atteinte de l'altitude cible
    gain = 0.1;
    max_rate = 800;
    dt = 1;

    % Déterminer l'état initial basé sur l'altitude actuelle
    if current_altitude == 0
        if desired_altitude > 0
            state = "CHANGEMENT_ALT";
            if (taux_input < 0) && (angle_input < 0)
                state = "AU_SOL";
                climb_rate = 0;
                attack_angle = 0;
                new_altitude = 0;
                return; % Sortie immédiate pour éviter tout calcul inutile
            end
        else
            if (taux_input < 0) && (angle_input < 0)
                state = "AU_SOL";
                climb_rate = 0;
                attack_angle = 0;
                new_altitude = 0;
                return; % Sortie immédiate pour éviter tout calcul inutile
            end
        end
    else
        state = "CHANGEMENT_ALT";
    end

    % Si l'utilisateur fournit un taux et un angle, on les utilise directement
    if (taux_input ~= 0) && (angle_input ~= 0)
        
        % Prendre en compte es valeurs fournies par l'utilisateur...
        error_alt = desired_altitude - current_altitude;
        climb_rate = taux_input;
        attack_angle = angle_input;
        
        % ...jusqu'a ce que l'on s'approche a une certaine altitude de l'altitude desiree.
        % Réduction progressive du taux en approche de l'altitude désirée
        if abs(error_alt) < 2000
            
            % Calcul automatique du taux de montée basé sur l'erreur d'altitude
            error_alt = desired_altitude - current_altitude;
            climb_rate = max(min(gain * error_alt, max_rate), -max_rate);  % Limiter le taux
            
            % Calcul automatique de l'angle selon la puissance du moteur.
            attack_angle = angle_input + (engine_power / 100) * 10;   
            if engine_power < 50
                attack_angle = attack_angle + (1 - engine_power / 100) * 10;  
            else
                attack_angle = attack_angle - ((engine_power - 50) / 50) * 10;
                if abs(error_alt) < 500  
                    attack_angle = attack_angle * error_alt/500;  
                end
            end
    
            % Ajustement de l'angle d'attaque en fonction de l'erreur d'altitude
            if error_alt < 0
                attack_angle = -attack_angle;
            end
        end
    else
        % Calcul automatique du taux de montée basé sur l'erreur d'altitude
        error_alt = desired_altitude - current_altitude;
        climb_rate = max(min(min(gain * error_alt, (engine_power-20)*10), max_rate), -(engine_power-20)*10);  % Limiter le taux

        % Réduction progressive du taux en approche de l'altitude désirée
        if abs(error_alt) < 500  
            climb_rate = climb_rate * 0.5;  
        end
        
        % Calcul de l'angle d'attaque basé sur la puissance moteur
        base_angle = 5;
        attack_angle = base_angle + (engine_power / 100) * 10;
        if engine_power < 50
            attack_angle = attack_angle + (1 - engine_power / 100) * 10;  
        else
            attack_angle = attack_angle - ((engine_power - 50) / 50) * 10;
            if abs(error_alt) < 500  
                attack_angle = attack_angle * error_alt/500;  
            end
        end

        % Ajustement de l'angle d'attaque en fonction de l'erreur d'altitude
        if error_alt < 0
            attack_angle = -attack_angle;
        end
    end

    % Limiter l'angle d'attaque à ±16°
    attack_angle = max(min(attack_angle, 16), -16);
    
    % Si l'angle d'attaque atteint 15° ou plus, déclencher le décrochage (chute libre)
    if abs(attack_angle) >= 15 && abs(attack_angle) <= 16
        state = "CHUTE_LIBRE";  
        climb_rate = -max_rate;  
    end

    % Mise à jour de l'altitude
    new_altitude = current_altitude + climb_rate * dt * 3.281;  % Car le taux est en ft/min

    % Vérification si on a atteint l'altitude cible
    if abs(new_altitude - desired_altitude) < seuil_proximite
        new_altitude = desired_altitude;
        climb_rate = 0;
        attack_angle = 0;
        state = "VOL_CROISIERE";
    end

    % Vérification de l'altitude maximale
    if new_altitude >= altitude_max
        new_altitude = altitude_max;
        state = "VOL_CROISIERE";
        climb_rate = 0;
        attack_angle = 0;
    end

    % S'assurer que l'avion reste au sol si l'altitude devient négative
    if new_altitude <= 0
        new_altitude = 0;
        climb_rate = 0;
        attack_angle = 0;
        state = "AU_SOL"; 
    end
end

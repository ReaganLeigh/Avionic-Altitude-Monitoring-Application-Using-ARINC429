%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Nom du fichier : AvionicsUI.m
% Description   : Interface utilisateur MATLAB pour la simulation avionique.
% Auteur        : [Ton Nom]
% Date          : [Date de création ou de dernière modification]
% Version       : 1.0
%
% Ce fichier contient la définition d'une application MATLAB App Designer
% permettant de simuler des données avioniques, telles que l'altitude,
% le taux de montée, et l'angle d'attaque, avec visualisation graphique.
%
% Fonctionnalités :
% - Entrée de paramètres (altitude désirée, taux de montée, angle d'attaque)
% - Simulation dynamique à intervalles réguliers (0.5 s)
% - Affichage en temps réel des données simulées
% - Visualisation de l'évolution de l'altitude et du profil aérodynamique
%
% Note : Ce fichier requiert les fonctions encodeAlt_Arinc429, encodeTaux_Arinc429,
%        encodeAOA_Arinc429, decodeAlt_Arinc429, decodeTaux_Arinc429,
%        decodeAOA_Arinc429, et calculator_comm.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

classdef AvionicsUI < matlab.apps.AppBase
    %% Public properties (UI components)
    properties (Access = public)
        UIFigure                        matlab.ui.Figure
        DesiredAltitudeEditField        matlab.ui.control.NumericEditField
        DesiredAltitudeEditFieldLabel   matlab.ui.control.Label
        ClimbRateEditField              matlab.ui.control.NumericEditField
        ClimbRateEditFieldLabel         matlab.ui.control.Label
        AngleAttackEditField            matlab.ui.control.NumericEditField
        AngleAttackEditFieldLabel       matlab.ui.control.Label
        EnginePowerSlider               matlab.ui.control.Slider
        EnginePowerSliderLabel          matlab.ui.control.Label
        UpdateButton                    matlab.ui.control.Button
        AltitudeDisplayLabel            matlab.ui.control.Label
        ClimbRateDisplayLabel           matlab.ui.control.Label
        AngleAttackDisplayLabel         matlab.ui.control.Label
        AvionicsStateDisplayLabel       matlab.ui.control.Label
        AltitudeAxes                    matlab.ui.control.UIAxes
        AeroProfileAxes                 matlab.ui.control.UIAxes
        InputPanel                      matlab.ui.container.Panel
        ResultsPanel                    matlab.ui.container.Panel
        StatePanel                      matlab.ui.container.Panel
    end

    %% Private properties
    properties (Access = private)
        CurrentAltitude double = 0;
        UpdateTimer timer;
        TimeElapsed double = 0;
        AltitudeHistory double = [];
        TimeHistory double = [];
        LatchedDesiredAltitude double = 10000;
        LatchedTauxInput double = 0;
        LatchedAngleInput double = 0;
        LatchedEnginePower double = 80;
    end

    %% Private methods
    methods (Access = private)
        function updateButtonPushed(app, ~)
            app.LatchedDesiredAltitude = app.DesiredAltitudeEditField.Value;
            app.LatchedTauxInput = app.ClimbRateEditField.Value;
            app.LatchedAngleInput = app.AngleAttackEditField.Value;
            app.LatchedEnginePower = app.EnginePowerSlider.Value;
            app.startContinuousUpdate();
        end

        function continuousUpdate(app)
            desired_altitude = app.LatchedDesiredAltitude;
            taux_input       = app.LatchedTauxInput;
            angle_input      = app.LatchedAngleInput;
            engine_power     = app.LatchedEnginePower;
            current_altitude = app.CurrentAltitude;

            % Si l'altitude désirée est négative, on la considère comme une valeur non définie (comportement par défaut)
            if desired_altitude <= 0
                desired_altitude = 0;  % Assurez-vous que l'altitude désirée ne soit pas négative
                word_alt_in   = encodeAlt_Arinc429(desired_altitude, "CHANGEMENT_ALT");
            else
                word_alt_in   = encodeAlt_Arinc429(desired_altitude, "CHANGEMENT_ALT");
            end

            word_taux_in  = encodeTaux_Arinc429(taux_input);
            word_alpha_in = encodeAOA_Arinc429(angle_input);

            [word_alt_out, word_taux_out, word_alpha_out] = calculator_comm(... 
                word_alt_in, word_taux_in, word_alpha_in, current_altitude, engine_power);

            decoded_alt   = decodeAlt_Arinc429(word_alt_out);
            decoded_taux  = decodeTaux_Arinc429(word_taux_out);
            decoded_alpha = decodeAOA_Arinc429(word_alpha_out);

            app.CurrentAltitude = decoded_alt.value;
            app.TimeElapsed = app.TimeElapsed + 0.5;

            app.AltitudeHistory = [app.AltitudeHistory, app.CurrentAltitude];
            app.TimeHistory = [app.TimeHistory, app.TimeElapsed];

            app.AltitudeDisplayLabel.Text    = sprintf('Altitude: %.0f ft', decoded_alt.value);
            app.ClimbRateDisplayLabel.Text   = sprintf('Climb Rate: %.1f m/min', decoded_taux);
            app.AngleAttackDisplayLabel.Text = sprintf('Angle Attack: %.1f°', decoded_alpha);
            app.AvionicsStateDisplayLabel.Text = sprintf('State: %s', decoded_alt.plane_state);

            % Plot altitude vs time
            plot(app.AltitudeAxes, app.TimeHistory, app.AltitudeHistory, 'b', 'LineWidth', 2);
            xlabel(app.AltitudeAxes, 'Time (min)');
            ylabel(app.AltitudeAxes, 'Altitude (ft)');
            title(app.AltitudeAxes, 'Altitude vs Time');
            grid(app.AltitudeAxes, 'on');

            % Plot the rotating airfoil (representing angle of attack)
            angle_of_attack = decoded_alpha; % Angle of attack for aerodynamic profile

            % Define airfoil parameters (using NACA 4-digit airfoil)
            t = 0.12;  % Airfoil thickness (12% thickness to chord length)
            x = linspace(0, 1, 100);  % Chord length from 0 to 1

            % NACA 4-digit airfoil upper surface equation
            y = (t / 0.2) * (0.2969 * sqrt(x) - 0.1260 * x - 0.3516 * x.^2 + 0.2843 * x.^3 - 0.1015 * x.^4);

            % Lower surface equation (symmetry about the chord line)
            y_lower = -y;  % Simple symmetric airfoil (for demonstration)

            % Center the airfoil profile at (0, 0)
            airfoil_x = x - 0.5;  % Shift the x-coordinates to center the airfoil on the x-axis
            airfoil_y_upper = y;  % Upper surface of the airfoil
            airfoil_y_lower = y_lower;  % Lower surface of the airfoil

            % Calculate the rotation matrix for the given angle of attack
            rotation_matrix = [ cosd(-angle_of_attack), -sind(-angle_of_attack); 
                                sind(-angle_of_attack), cosd(-angle_of_attack)  ];

            % Create a matrix of airfoil points for both upper and lower surfaces
            airfoil_points_upper = rotation_matrix * [airfoil_x; airfoil_y_upper];
            airfoil_points_lower = rotation_matrix * [airfoil_x; airfoil_y_lower];

            % Clear previous airfoil plot before plotting the new one
            cla(app.AeroProfileAxes);

            % Plot the airfoil on the aerodynamic profile axis
            hold(app.AeroProfileAxes, 'on');
            plot(app.AeroProfileAxes, airfoil_points_upper(1,:), airfoil_points_upper(2,:), 'r-', 'LineWidth', 2);
            plot(app.AeroProfileAxes, airfoil_points_lower(1,:), airfoil_points_lower(2,:), 'b-', 'LineWidth', 2);

            % Plot the horizontal reference line (angle of attack reference)
            plot(app.AeroProfileAxes, [-0.6, 0.6], [0, 0], 'k--', 'LineWidth', 1); % Dotted horizontal line
            
            % Add surface labels
            text(app.AeroProfileAxes, 0, 0.25, 'Extrados', 'FontSize', 12, 'Color', 'black', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
            text(app.AeroProfileAxes, 0, -0.25, 'Intrados', 'FontSize', 12, 'Color', 'black', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
            
            % Add leading edge and trailing edge labels with vertical rotation
            text(app.AeroProfileAxes, -0.65, 0, 'Leading Edge', ...
                'FontSize', 12, 'Color', 'black', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'Rotation', 90);
            text(app.AeroProfileAxes, 0.65, 0, 'Trailing Edge', ...
                'FontSize', 12, 'Color', 'black', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'Rotation', 90);

            % Add angle of attack indicator (text on the graph)
            text(app.AeroProfileAxes, 0.5, 0.2, sprintf('AOA: %.1f°', angle_of_attack), ...
                'FontSize', 12, 'Color', 'black', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');

            % Set the axis properties
            axis(app.AeroProfileAxes, 'equal');  % Keep the aspect ratio of the airfoil correct
            xlim(app.AeroProfileAxes, [-0.6, 0.6]); % Limit the x-axis to fit the airfoil
            ylim(app.AeroProfileAxes, [-0.3, 0.3]); % Limit the y-axis to fit the airfoil
            title(app.AeroProfileAxes, 'Angle of Attack (°)');
            grid(app.AeroProfileAxes, 'on');
            axis(app.AeroProfileAxes, 'off'); % Remove x and y axes
            hold(app.AeroProfileAxes, 'off');
        end

        function startContinuousUpdate(app)
            if isempty(app.UpdateTimer) || ~isvalid(app.UpdateTimer)
                app.UpdateTimer = timer('ExecutionMode','fixedRate','Period',0.5,...
                    'TimerFcn', @(~,~) app.continuousUpdate()); % Adjusted callback signature
            end
            if strcmp(app.UpdateTimer.Running, 'off')
                start(app.UpdateTimer);
            end
        end
    end

    %% Public methods
    methods (Access = public)
        function app = AvionicsUI
            createComponents(app)
            registerApp(app, app.UIFigure)
            if nargout == 0
                clear app
            end
        end

        function delete(app)
            if ~isempty(app.UpdateTimer) && isvalid(app.UpdateTimer)
                stop(app.UpdateTimer);
                delete(app.UpdateTimer);
            end
            delete(app.UIFigure)
        end
    end

    %% Create UI components
    methods (Access = private)
        function createComponents(app)
            app.UIFigure = uifigure('Position',[100 100 800 500],'Name','Avionics Simulator');

            % Create Panels for grouping elements
            app.InputPanel = uipanel(app.UIFigure, 'Title', 'Input Parameters', 'Position', [20, 340, 350, 150]);
            app.ResultsPanel = uipanel(app.UIFigure, 'Title', 'Current Parameters', 'Position', [20, 180, 350, 150]);
            app.StatePanel = uipanel(app.UIFigure, 'Title', 'Aircraft State', 'Position', [20, 20, 350, 150]);

            % Create UI components within Input Panel
            app.DesiredAltitudeEditField = uieditfield(app.InputPanel, 'numeric', 'Position', [140, 100, 200, 22]);
            app.DesiredAltitudeEditFieldLabel = uilabel(app.InputPanel, 'Position', [10, 100, 120, 22], 'Text', 'Desired Altitude (ft)');
            app.ClimbRateEditField = uieditfield(app.InputPanel, 'numeric', 'Position', [140, 70, 200, 22]);
            app.ClimbRateEditFieldLabel = uilabel(app.InputPanel, 'Position', [10, 70, 120, 22], 'Text', 'Rate of Climb (m/min)');
            app.AngleAttackEditField = uieditfield(app.InputPanel, 'numeric', 'Position', [140, 40, 200, 22]);
            app.AngleAttackEditFieldLabel = uilabel(app.InputPanel, 'Position', [10, 40, 120, 22], 'Text', 'Angle of Attack (°)');
            
            % Create Button to Update Parameters
            app.UpdateButton = uibutton(app.InputPanel, 'Text', 'Update Parameters', 'Position', [10, 10, 330, 22], ...
                                        'ButtonPushedFcn', @(btn, event) app.updateButtonPushed(event));

            % Create UI components within Current Parameters Panel
            app.AltitudeDisplayLabel = uilabel(app.ResultsPanel, 'Position', [10, 100, 250, 22], 'Text', 'Altitude: 0 ft');
            app.ClimbRateDisplayLabel = uilabel(app.ResultsPanel, 'Position', [10, 80, 250, 22], 'Text', 'Rate of Climb: 0 m/min');
            app.AngleAttackDisplayLabel = uilabel(app.ResultsPanel, 'Position', [10, 60, 250, 22], 'Text', 'Angle Attack: 0°');
            app.EnginePowerSlider = uislider(app.ResultsPanel, 'Position', [130, 40, 200, 3]);
            app.EnginePowerSliderLabel = uilabel(app.ResultsPanel, 'Position', [10, 40, 120, 22], 'Text', 'Engine Power (%)');

            % Create UI components within State Panel
            app.AvionicsStateDisplayLabel = uilabel(app.StatePanel, 'Position', [10, 60, 250, 22], 'Text', 'State: N/A');

            % Create the axes for altitude vs time and aerodynamic profile using uiaxes
            app.AltitudeAxes = uiaxes(app.UIFigure, 'Position', [400, 250, 350, 230]);
            app.AeroProfileAxes = uiaxes(app.UIFigure, 'Position', [400, 20, 350, 230]);

            % Set some initial values and formatting
            app.EnginePowerSlider.Value = 80;
        end
    end
end
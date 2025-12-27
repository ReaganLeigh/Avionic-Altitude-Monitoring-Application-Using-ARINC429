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
    end

    %% Private properties
    properties (Access = private)
        CurrentAltitude double = 0;
        UpdateTimer timer;
        % Latched input values – these will be updated when the user clicks Update.
        LatchedDesiredAltitude double = 10000;
        LatchedTauxInput double = 0;
        LatchedAngleInput double = 0;
        LatchedEnginePower double = 80;
    end

    %% Private methods
    methods (Access = private)
        % Callback for the "Update" button – latches new values and starts continuous update.
        function updateButtonPushed(app, event)
            % Latch the current input values from the UI fields.
            app.LatchedDesiredAltitude = app.DesiredAltitudeEditField.Value;
            app.LatchedTauxInput = app.ClimbRateEditField.Value;
            app.LatchedAngleInput = app.AngleAttackEditField.Value;
            app.LatchedEnginePower = app.EnginePowerSlider.Value;
            
            % Optionally, reset the current altitude if needed (or keep current simulation state)
            % app.CurrentAltitude = 0; 
            
            % Start (or restart) continuous update.
            app.startContinuousUpdate();
        end
        
        % Timer callback: update the outputs continuously using latched values.
        function continuousUpdate(app)
            % Use the latched values rather than reading directly from the UI.
            desired_altitude = app.LatchedDesiredAltitude;
            taux_input       = app.LatchedTauxInput;
            angle_input      = app.LatchedAngleInput;
            engine_power     = app.LatchedEnginePower;
            current_altitude = app.CurrentAltitude;
            
            % Encode the input values into Arinc429 words
            word_alt_in   = encodeAlt_Arinc429(desired_altitude, "CHANGEMENT_ALT");
            word_taux_in  = encodeTaux_Arinc429(taux_input);
            word_alpha_in = encodeAlpha_Arinc429(angle_input);
            
            % Send these words to the calculator module (via calculator_comm)
            [word_alt_out, word_taux_out, word_alpha_out] = calculator_comm(...
                word_alt_in, word_taux_in, word_alpha_in, current_altitude, engine_power);
            
            % Decode the results
            decoded_alt   = decodeAlt_Arinc429(word_alt_out);
            decoded_taux  = decodeTaux_Arinc429(word_taux_out);
            decoded_alpha = decodeAlpha_Arinc429(word_alpha_out);
            
            % Update the current altitude (simulate time progression)
            app.CurrentAltitude = decoded_alt.value;
            
            % Update the UI labels with the new values
            app.AltitudeDisplayLabel.Text    = sprintf('Altitude: %.2f ft', decoded_alt.value);
            app.ClimbRateDisplayLabel.Text     = sprintf('Climb Rate: %.2f m/min', decoded_taux);
            app.AngleAttackDisplayLabel.Text   = sprintf('Angle Attack: %.2f°', decoded_alpha);
            app.AvionicsStateDisplayLabel.Text = sprintf('State: %s', decoded_alt.plane_state);
        end
        
        % Start (or restart) the continuous update timer
        function startContinuousUpdate(app)
            if isempty(app.UpdateTimer) || ~isvalid(app.UpdateTimer)
                app.UpdateTimer = timer('ExecutionMode','fixedRate','Period',0.5,...
                    'TimerFcn',@(~,~) app.continuousUpdate());
            end
            % Check if the timer is off before starting it
            if strcmp(app.UpdateTimer.Running, 'off')
                start(app.UpdateTimer);
            end
        end

    end

    %% Public methods
    methods (Access = public)
        % Constructor
        function app = AvionicsUI
            createComponents(app)
            registerApp(app, app.UIFigure)
            if nargout == 0
                clear app
            end
        end

        % Destructor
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
            app.UIFigure = uifigure('Position',[100 100 600 400],'Name','Avionics Simulator');
            app.DesiredAltitudeEditFieldLabel = uilabel(app.UIFigure,...
                'Position',[20 350 140 22],'Text','Desired Altitude (ft):');
            app.DesiredAltitudeEditField = uieditfield(app.UIFigure, 'numeric',...
                'Position',[170 350 100 22],'Value',10000);
            app.ClimbRateEditFieldLabel = uilabel(app.UIFigure,...
                'Position',[20 310 140 22],'Text','Climb Rate (m/min):');
            app.ClimbRateEditField = uieditfield(app.UIFigure, 'numeric',...
                'Position',[170 310 100 22],'Value',0);
            app.AngleAttackEditFieldLabel = uilabel(app.UIFigure,...
                'Position',[20 270 140 22],'Text','Angle Attack (°):');
            app.AngleAttackEditField = uieditfield(app.UIFigure, 'numeric',...
                'Position',[170 270 100 22],'Value',0);
            app.EnginePowerSliderLabel = uilabel(app.UIFigure,...
                'Position',[20 230 140 22],'Text','Engine Power (%):');
            app.EnginePowerSlider = uislider(app.UIFigure,...
                'Position',[170 240 200 3],'Limits',[0 100],'Value',80);
            app.UpdateButton = uibutton(app.UIFigure, 'push',...
                'Position',[20 180 100 30],'Text','Update',...
                'ButtonPushedFcn', @(btn,event) updateButtonPushed(app, event));
            app.AltitudeDisplayLabel = uilabel(app.UIFigure,...
                'Position',[20 130 300 22],'Text','Altitude: ');
            app.ClimbRateDisplayLabel = uilabel(app.UIFigure,...
                'Position',[20 100 300 22],'Text','Climb Rate: ');
            app.AngleAttackDisplayLabel = uilabel(app.UIFigure,...
                'Position',[20 70 300 22],'Text','Angle Attack: ');
            app.AvionicsStateDisplayLabel = uilabel(app.UIFigure,...
                'Position',[20 40 300 22],'Text','State: ');
        end
    end
end

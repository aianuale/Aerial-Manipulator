% ------------------------------------------------------------------------
% ------------------------------------------------------------------------
% ------------------------------------------------------------------------
% MOTOR CHARACTERIZATION PLOTTER
%
%   1. use getData() to read the servo_stats.csv output of tview into table
%   2. call any of the functions to plot different quantities
%
%
% ------------------------------------------------------------------------
% important functions:
%
%   getData(filepath)
%       -> takes servo_stats.csv stored in filepath, collects columns of
%       interest, and outputs them in a table
%       -> calls crop(table) to zero to time of position command
%   crop(table)
%       -> finds the row at which position hold was initially commanded and
%       removes all rows above it and zeros the new time data
%   torqueCompare(table1, table2, ...tablen)
%       -> takes n amount of tables and plots their torque vs time data
%   getVals(table1, table2, ...tablen)
%       -> takes n amount of tables and extracts the torque, q-axis
%       current, etc data for the point closest to time = 10s and prints 
%       their values in the command window
%   powerTorque(table1, table2, ....tablen)
%       -> creates, graphs, and returns a quadratic fit for power vs torque
%       data from multiple trials
%   currentTorqueCompare(table1, table2)
%       -> plots torque-normalized current vs. time for two tables
%   heatingRate(table1, table2)
%       -> plots temperature vs time of 2 tables and creates a linear fit 
%       to estimate heating rate 
%
% ------------------------------------------------------------------------
% ------------------------------------------------------------------------
% ------------------------------------------------------------------------

clear; close all;

folder1 = 'example\folder';   
folder2 = 'example\folder2'; 


% create cleaned, zeroed data tables
test = getdata([folder1 'test1_1']); test2 = getdata([folder1 'test2_1']);
a12 = getdata([folder1 '0.12Nm']);
a18 = getdata([folder1 '0.18Nm']);
a27 = getdata([folder1 '0.27Nm']); 
a36 = getdata([folder1 '0.36Nm']);
a39 = getdata([folder1 '0.39Nm']); 
a42 = getdata([folder1 '0.42Nm']); 
a49 = getdata([folder1 '0.49Nm']);
a65 = getdata([folder1 '0.65Nm']);
a70 = getdata([folder1 '0.70Nm']);
a78 = getdata([folder1 '0.78Nm']);
a85 = getdata([folder1 '0.85Nm']);
a90 = getdata([folder1 '0.90Nm']);

z73 = getdata([folder2 '0.70Nm']);

torqueCompare(a18,a27,a36,a39,a42,a49,a65,a70,a78,a85,a90);
currentCompare(test,a12,a18,a27,a36,a39,a42,a49,a65,a70,a78,a85,a90);



















%% functions

function [data] = getdata(filename)
    servo_stats_filename = [filename '_servo_stats.csv'];
    servo_stats = readtable(servo_stats_filename);

    % qtys of interest
    time = servo_stats.timestamp;
    position = servo_stats.position;
    torque = servo_stats.torque_Nm;
    current = servo_stats.q_A;
    dcurrent = servo_stats.d_A;
    temp = servo_stats.fet_temp_C;
    ctrl_pos = servo_stats.control_position;
    error = ctrl_pos - position;
    Vbus = servo_stats.bus_V;
    power_out = servo_stats.power_W;

    data = table(time,position,torque,current,dcurrent,temp,ctrl_pos,error,Vbus,power_out);
    data = crop(data);
end


function [output] = crop(input)
    ctrl_pos = input.ctrl_pos;
    i0 = find(~isnan(ctrl_pos),1);
    output = input(i0:end,:);
    output.time = output.time - output.time(1);
    output.time = interpolate(output.time);
end


function [output] = interpolate(input)
    l = length(input);
    output = linspace(input(1),input(l),l)';
end


function [] = torqueCompare(varargin)
    n = length(varargin);

    figure(); hold on; grid on;
    for i = 1:n
        data = varargin{i};
        plot(data.time, data.torque*-1);
    end
    title("CubeMars AKE60-8: Torque-Time Ratings");
    xlabel("time [s]");
    ylabel("torque [Nm]");
    xline(10,'--');
    xlim([0 15]);
    ylim([0,1]);
    pos = get(gcf, 'Position');
    set(gcf, 'Position', [pos(1), pos(2), pos(3)*0.9, pos(4)*0.9]);
    fontsize(gcf, 14, 'points');

end


function [] = tempCompare(varargin)
    n = length(varargin);

    figure(); hold on; grid on;
    for i = 1:n
        data = varargin{i};
        plot(data.time, data.temp);
    end
    title("fet\_temp\_C vs time");
    xlabel("time [s]");
    ylabel("temp [^\circC]");
end

function [] = currentCompare(varargin)
    n = length(varargin);

    figure(); hold on; grid on;
    for i = 1:n
        data = varargin{i};
        plot(data.time, data.current);
    end
    title("output current vs time");
    xlabel("time [s]");
    ylabel("current [A]");
    xline(10,'--');
    xlim([0 15]);

    figure(); hold on; grid on;
    for i = 1:n
        data = varargin{i};
        plot(data.time, data.dcurrent);
    end
    title("d-axis current vs time");
    xlabel("time [s]");
    ylabel("current [A]");
    xline(10,'--');
    xlim([0 15]);
end

function [] = errorCompare(varargin)
    n = length(varargin);

    figure(); hold on; grid on;
    for i = 1:n
        data = varargin{i};
        plot(data.time, data.error*360/8);
    end
    title("positional error vs time");
    xlabel("time [s]");
    ylabel("error [deg]");
    xline(10,'--');
    yline(0);
  
end


function [] = voltageCompare(varargin)
    n = length(varargin);

    figure(); hold on; grid on;
    for i = 1:n
        data = varargin{i};
        plot(data.time, data.Vbus);
    end
    title("bus voltage vs time");
    xlabel("time [s]");
    ylabel("voltage [V]");
    xline(10,'--');
    xlim([0 15]);
end


function [] = currentInput(varargin)
    n = length(varargin);

    figure(); hold on; grid on;
    for i = 1:n
        data = varargin{i};
        plot(data.time, data.power_out./data.Vbus);
    end
    title("input current vs time");
    xlabel("time [s]");
    ylabel("current [A]");
    xline(10,'--');
    xlim([0 15]);
end


function [] = powerCompare(varargin)
    n = length(varargin);

    figure(); hold on; grid on;
    for i = 1:n
        data = varargin{i};
        plot(data.time, data.power_out);
    end
    title("output power vs time");
    xlabel("time [s]");
    ylabel("power [W]");
    xline(10,'--');
    xlim([0 15]);
end


function [] = getVals(varargin)
    n = length(varargin);

    for i = 1:n
        data = varargin{i};
        [~, t10] = min(abs(data.time - 10));
        t = abs(data.torque(t10));
        p_in = abs(data.power_out(t10)); 
        v_bus = abs(data.Vbus(t10)); 
        i_in = p_in/v_bus; 
        i_out = abs(data.current(t10));

        disp(['Torque = ' num2str(t) ' Nm']);
        disp(['Power in = ' num2str(p_in) ' W']);
        disp(['V_bus = ' num2str(v_bus) ' V']);
        disp(['Current in = ' num2str(i_in) ' A']);
        disp(['Current out = ' num2str(i_out) ' A']);

    end
end


function [quadratic_fit] = powerTorque(varargin)
    eta = 0.9;
    n = length(varargin);

    torque = zeros(n,1);
    power = zeros(n,1);

    figure(); hold on; grid on;
    for i = 1:n
        data = varargin{i};

        plot(data.time, data.power_out./data.Vbus./data.torque./eta, ...
            'HandleVisibility','off');

        [~, t10] = min(abs(data.time - 10));

        torque(i) = abs(data.torque(t10));
        power(i) = abs(data.power_out(t10)./eta);
    end

    torque = torque*8;

    title("current in : torque out");
    xlabel("time [s]");
    ylabel("current : torque [A/Nm]");
    xline(10,'--','HandleVisibility','off');
    xlim([0 15]);

    % Filter valid data
    valid = isfinite(torque) & isfinite(power) & ...
            torque > 0 & power > 0;

    % Quadratic fit
    quadratic_fit = polyfit(torque(valid), power(valid), 2);

    % Extract coefficients
    a = quadratic_fit(1);
    b = quadratic_fit(2);
    c = quadratic_fit(3);

    % Generate fit curve
    xFit = linspace(min(torque(valid)), max(torque(valid)), 100);
    yFit = polyval(quadratic_fit, xFit);

    % Plot data and fit
    figure(); hold on; grid on;

    scatter(torque, power, 'HandleVisibility','off');

    plot(xFit, yFit, '--', 'LineWidth', 1.5, ...
        'DisplayName', sprintf('$P = %.3f x^2 %+.3f x %+.3f$', a, b, c));

    title("moteus power draw : torque out");
    xlabel("torque [Nm]");
    ylabel("power [W]");

    legend('show', 'Interpreter', 'latex');

    pos = get(gcf, 'Position');
    set(gcf, 'Position', ...
        [pos(1), pos(2), pos(3)*0.9, pos(4)*0.9]);

    fontsize(gcf, 14, 'points');

    % Display coefficients
    disp(['a = ' num2str(a)]);
    disp(['b = ' num2str(b)]);
    disp(['c = ' num2str(c)]);
    disp(['Quadratic fit = ' num2str(quadratic_fit)]);
end


function [] = currentTorqueCompare(bd,pg)

    figure(); hold on; grid on;

    ogbd = plot(bd.time, bd.current./bd.torque,'DisplayName', 'SunnySky V4006', 'LineWidth', 1);
    ogpg = plot(pg.time, pg.current./pg.torque, 'DisplayName', 'CubeMars AKE60-8', 'LineWidth', 1);

    plot(bd.time, bd.current./bd.torque./3.2, '--', 'Color', ogbd.Color,  'DisplayName', 'SunnySky V4006 + belt drive', 'LineWidth', 1);
    plot(pg.time, pg.current./pg.torque./8, '--', 'Color', ogpg.Color,  'DisplayName', 'CubeMars AKE60-8 + gearbox', 'LineWidth', 1);

    title("Current Consumption, Torque-Normalized");
    xlabel("time [s]");
    ylabel("current per torque [A/Nm]");
    xline(10,'--', 'HandleVisibility','off');
    xlim([0 15]);


    pos = get(gcf, 'Position');
    set(gcf, 'Position', [pos(1), pos(2), pos(3)*0.9, pos(4)*0.9]);

    fontsize(gcf, 14, 'points');
    legend(FontSize=10);

    figure(); grid on; hold on;

    plot(bd.time, bd.temp,'DisplayName', 'SunnySky V4006', 'LineWidth', 1);
    plot(pg.time, pg.temp, 'DisplayName', 'CubeMars AKE60-8', 'LineWidth', 1);

    title("Driver FET Temperature");
    ylabel("temperature [$^\circ$C]", Interpreter='latex');
    xlabel("time [s]");
    xline(10,'--', 'HandleVisibility','off');
    xlim([0 15]);

    pos = get(gcf, 'Position');
    set(gcf, 'Position', [pos(1), pos(2), pos(3)*0.9, pos(4)*0.9]);

    fontsize(gcf, 14, 'points');
    legend(FontSize=10);

end


function [] = heatingRate(bd,pg)
    
    % Specify fitting range
    x_min = 5;
    x_max = 10;

    dataset = {bd,pg};

    for i = 1:2
        data = dataset{i};
        idx = data.time >= x_min & data.time <= x_max;
        
        x_fit = data.time(idx);
        y_fit = data.temp(idx);
        
        p = polyfit(x_fit, y_fit, 1);
        
        y_pred = polyval(p, x_fit);

        % Goodness of fit
        SS_res = sum((y_fit - y_pred).^2);
        SS_tot = sum((y_fit - mean(y_fit)).^2);
        
        R2 = 1 - SS_res/SS_tot;
        RMSE = sqrt(mean((y_fit - y_pred).^2));
        
        % Display results
        fprintf('Dataset %d:\n', i);
        fprintf('Slope = %.4f\n', p(1));
        fprintf('Intercept = %.4f\n', p(2));
        fprintf('R^2 = %.4f\n', R2);
        fprintf('RMSE = %.4f\n\n', RMSE);
        
        %figure; hold on; grid on;
        plot(x_fit, y_pred, '-','LineWidth', 2, 'HandleVisibility','off');

        fprintf('y = %.4fx + %.4f\n', p(1), p(2));
    end

end


% =========================================================================
% EGME 437: Space Flight & Orbital Mechanics | Fall 2026
% Project Part 1: MRO Trade Study
%
% File Name:    mro_fuel_trade.m
% Student Name: Aleksander Basurto
% Due Date:     November 10, 2026
%
% Description:
%   Calculates orbital transfers, delta-v, and propellant consumption.
%
% Inputs:
%   altitudes - 1xN array of perigee altitudes in km
%
% =========================================================================

function [results] = mro_fuel_trade(altitudes)

% Define spacecraft and Mars parameters
m0 = 1030;          % Initial spacecraft mass (kg)
Isp = 230;          % Specific impulse (s)
g0 = 9.80665;       % Standard gravity (m/s^2)
e = 0.0085;         % Orbit eccentricity
mu = 42828;         % Mars gravitational parameter (km^3/s^2)
R = 3396;           % Mars radius (km)
margin = 0.05;      % 5% delta-v design margin
fuel_i = 132;       % Initial Fuel (kg)
fuel_max = 13.2;    % Max fuel allocation limit

% Determine the number of transfer legs from the supplied altitude array
numLegs = numel(altitudes) - 1; %counts how many values are inside the altitude array

% Validate that at least one transfer is defined. (MATLAB AI RECOMMENDED)
if numLegs < 1
    error('altitudes must contain at least two orbital altitudes.');
end

% Plan 1:
% Leg 1: 290 -> 395
% Leg 2: 395 -> 370
% Leg 3: 370 -> 290

% Initial spacecraft mass
% This starts at the original mass and gets updated after each transfer
current_mass = m0;

% Initialize arrays
% zeros creates arrays filled with zeros to store the results for each leg
deltaV_tot = zeros(1,numLegs); % The (1,numLegs) means one row with one space for each transfer leg
deltaV_margin = zeros(1,numLegs);
deltaV_raw_ms = zeros(1,numLegs);
deltaV_margin_ms = zeros(1,numLegs);

delta_mass_raw = zeros(1,numLegs);
delta_mass_total = zeros(1,numLegs);
extra_fuel = zeros(1,numLegs);

transf_time = zeros(1,numLegs);
massAfterLeg = zeros(1,numLegs);

% Calculations per leg
% The for loop repeats the calculations for each transfer in the altitude array
for i = 1:numLegs

% Position 1
    r_pi = R + altitudes(i); % (i) tells MATLAB which altitude we are currently using
    r_ai = r_pi * ((1+e)/(1-e));

 % Position 2
    r_p2 = R + altitudes(i+1);  %(i+1) moves to the next altitude in the array
    r_a2 = r_p2 * ((1+e)/(1-e));

    % Semi-Major Axis
    a_i = (r_pi + r_ai)/2;
    a_2 = (r_p2 + r_a2)/2;

    %  Transfer orbit
    % This checks if the next orbit is higher or lower than the current orbit
    if altitudes(i+1) > altitudes(i); % Identifies that distance increases (ex. 290km -> 395km)

        % if it increases then that means - Orbital Raising
        r_tp = r_pi; % Radius of perigee for transfer orbit = Initial perigee
        r_ta = r_a2; % Radius of apogee for transfer orbit = Final apogee
        r_start = r_pi;
        r_end = r_a2;

    else

        % if it decreases that means - Orbital Lowering
        r_tp = r_p2; % Radius of perigee for transfer orbit = Final perigee
        r_ta = r_ai; % Radius of apogee for transfer orbit = Initial apogee
        r_start = r_ai;
        r_end = r_p2;

    end

    % Find transfer semi-major axis
    % This uses the transfer orbit perigee and apogee to find its semi-major axis
    a_t = (r_tp + r_ta)/2;

    % Hohmann Transfer - Vis-viva equation
    % Calculcate Velocities
    v_i = sqrt(mu * (2/r_start - 1/a_i)); % v_i = initial velocity
    v_f = sqrt(mu * (2/r_end - 1/a_2));   % v_f = final velocity

    v_tp = sqrt(mu * (2/r_start - 1/a_t)); % v_tp = transfer velocity @ start
    v_ta = sqrt(mu * (2/r_end - 1/a_t));   % v_ta = transfer velocity @ end

    % Calculate delta-v
    deltaVi = abs(v_tp - v_i);
    deltaVf = abs(v_f - v_ta);

    % These are the two burns needed to complete the Hohmann transfer
    burn1 = deltaVi;
    burn2 = deltaVf;

    % Total raw delta-v
    deltaV_tot(i) = burn1 + burn2;

    % Apply 5% design margin
    % This increases the total delta-v by 5% to account for the design margin
    deltaV_margin(i) = (1 + margin)*deltaV_tot(i);

    % Convert delta-v from km/s to m/s
    % Multiply by 1000 because the fuel calculation uses m/s.
    deltaV_raw_ms(i) = deltaV_tot(i)*1000;
    deltaV_margin_ms(i) = deltaV_margin(i)*1000;

    % Calculate propellant mass
    % current_mass is used so each leg starts with the updated s/c mass
    delta_mass_raw(i) = current_mass*(1 - exp(-deltaV_raw_ms(i)/(Isp*g0)));

    delta_mass_total(i) = current_mass*(1 - exp(-deltaV_margin_ms(i)/(Isp*g0)));

    % This subtracts the raw fuel from the fuel needed with the 5% margin
    extra_fuel(i) = delta_mass_total(i) - delta_mass_raw(i);

    % Remaining s/c mass after each leg
    % Subtract the fuel used so the next leg starts with the new spacecraft mass
    current_mass = current_mass - delta_mass_total(i);
    massAfterLeg(i) = current_mass;

    % Calculate Transfer Time
    transf_time(i) = pi*sqrt(a_t^3/mu)/3600;% Divide by 3600 to convert to hours


end

% Totals:
% sum adds all the values in each array to get the mission totals.
total_transf_time = sum(transf_time);
total_deltaV_raw = sum(deltaV_tot);
total_deltaV_margin = sum(deltaV_margin);
total_fuel_raw = sum(delta_mass_raw);
total_fuel_margin = sum(extra_fuel);
total_fuel = sum(delta_mass_total);

% Remaining Fuel
% Subtract the fuel used from the original usable fuel and max limit
rem_fuel = fuel_i - total_fuel;
rem_alloc = fuel_max - total_fuel;

% Does plan meet fuel allocation limit of 13.2kg (MATLAB AI RECCOMENDED)
% This checks if the total fuel used is within the allowed 13.2 kg limit.
if total_fuel <= fuel_max
    allocationStatus = 'Plan meets the fuel allocation limit.';
else
    allocationStatus = 'Plan exceeds the fuel allocation limit.';
end

% Text displays fprints
fprintf('\n--------------------------------------------------------------------------------\n');
fprintf('MRO ORBITAL MANEUVER TRADE ANALYSIS REPORT\n');
fprintf('--------------------------------------------------------------------------------\n');
fprintf('Initial Spacecraft Wet Mass  = %8.2f kg\n',m0);
fprintf('Initial Usable Propellant    = %8.2f kg\n',fuel_i);
fprintf('Propellant Budget Ceiling    = %8.2f kg\n',fuel_max);
fprintf('Flight Design Margin         = %8.1f %%\n',margin*100);
fprintf('Total Transfer Legs          = %d (%d Impulses Total)\n',numLegs,2*numLegs);
fprintf('------------------------------------------------------------\n');
fprintf('LEG-BY-LEG MANEUVER BREAKDOWN:\n');
fprintf('------------------------------------------------------------\n');

% MATLAB RECCOMENDED
% This second for loop displays the results for each transfer leg.
for i = 1:numLegs

    % %g displays the altitude values and %d displays the leg number.
    fprintf('Leg %d: %g km -> %g km | Raw Delta-V: %.3f m/s | Fuel: %.2f kg\n',i,altitudes(i),altitudes(i+1),deltaV_raw_ms(i),delta_mass_total(i));

    fprintf('  Transfer Time of Flight    = %7.2f hr\n',transf_time(i));
    fprintf('  Raw Required Delta-V       = %7.4f km/s (%5.2f m/s)\n',deltaV_tot(i),deltaV_raw_ms(i));
    fprintf('  Margin Delta-V (1.05x)     = %7.4f km/s (%5.2f m/s)\n',deltaV_margin(i),deltaV_margin_ms(i));
    fprintf('  Raw Propellant Mass        = %7.2f kg\n',delta_mass_raw(i));
    fprintf('  Additional 5%% Margin Mass  = %7.2f kg\n',extra_fuel(i));
    fprintf('  Total Leg Fuel Consumed    = %7.2f kg\n',delta_mass_total(i));
    fprintf('  Remaining Spacecraft Mass  = %8.2f kg\n',massAfterLeg(i));

end

% Summary
% These lines display the total results for the entire mission.

fprintf('\n------------------------------------------------------------\n');
fprintf('CAMPAIGN MISSION SUMMARY:\n');
fprintf('------------------------------------------------------------\n');
fprintf('Total Transfer Time (TOF)    = %8.2f hours\n',total_transf_time);
fprintf('Total Raw Delta-V            = %8.4f km/s\n',total_deltaV_raw);
fprintf('Total Margin Delta-V         = %8.4f km/s\n',total_deltaV_margin);
fprintf('Total Raw Propellant Mass    = %8.2f kg\n',total_fuel_raw);
fprintf('Total Margin Propellant Mass = %8.2f kg\n',total_fuel_margin);
fprintf('Total Propellant Consumed    = %8.2f kg\n',total_fuel);
fprintf('\nRemaining Usable Fuel        = %8.2f kg\n',rem_fuel);
fprintf('Remaining Allocation Budget  = %+8.2f kg\n',rem_alloc);
fprintf('Constraint Status            = %s\n',allocationStatus);
fprintf('------------------------------------------------------------\n');

% Store results
% The results structure saves the calculated values so they can be used outside this function.

results.transf_time = transf_time;
results.deltaV_tot = deltaV_tot;
results.deltaV_margin = deltaV_margin;
results.delta_mass_raw = delta_mass_raw;
results.extra_fuel = extra_fuel;
results.delta_mass_total = delta_mass_total;
results.massAfterLeg = massAfterLeg;

results.total_transf_time = total_transf_time;
results.total_deltaV_raw = total_deltaV_raw;
results.total_deltaV_margin = total_deltaV_margin;
results.total_fuel_raw = total_fuel_raw;
results.total_fuel_margin = total_fuel_margin;
results.total_fuel = total_fuel;
results.rem_fuel = rem_fuel;
results.rem_alloc = rem_alloc;
results.allocationStatus = allocationStatus;

end

% =========================================================================
% EGME 437: Space Flight & Orbital Mechanics | Fall 2026
% Project Part 1: MRO Trade Study
%
% File Name:    run_project_part1.m
% Due Date:     November 10, 2026
%
% Description:
%   Driver script to execute and log the MRO orbital maneuver trade study 
%   for candidate Plans 1, 2, and 3. Uses MATLAB's diary utility to capture 
%   the exact formatted output of each maneuver plan into a text file.
% =========================================================================

clear; clc;

% Define Student Information
student_name = 'Aleksander Basurto';

% Do not edit this line
run_date     = datestr(now, 'yyyy-mm-dd HH:MM:SS');

% 1. Start Session Logging (This file will save in the same folder as this script)
script_dir   = fileparts(mfilename('fullpath'));
log_filename = fullfile(script_dir, 'mro_trade_study_output.txt');

if exist(log_filename, 'file')
    delete(log_filename);
end
diary(log_filename);

% 2. Print Student Header Banner
fprintf('================================================================================\n');
fprintf('       EGME 437: Space Flight & Orbital Mechanics | Fall 2026\n');
fprintf('                 Project Part 1: MRO Trade Study\n');
fprintf('================================================================================\n');
fprintf('Student Name : %s\n', student_name);
fprintf('Execution Run: %s\n', run_date);
fprintf('================================================================================\n\n');

% 3. Execute Candidate Maneuver Plans (Runs each raw function report)
fprintf('>>> EXECUTING PLAN 1 (3 Legs / 6 Impulses) <<<\n');
mro_fuel_trade([290, 395, 370, 290]);

fprintf('\n>>> EXECUTING PLAN 2 (4 Legs / 8 Impulses) <<<\n');
mro_fuel_trade([290, 280, 275, 282, 290]);

fprintf('\n>>> EXECUTING PLAN 3 (2 Legs / 4 Impulses) <<<\n');
mro_fuel_trade([290, 325, 290]);

% 4. Stop Session Logging
diary off;

fprintf('\n================================================================================\n');
fprintf('SUCCESS: Raw execution output has been logged to "%s".\n', log_filename);
fprintf('Please convert/print "%s" to a PDF and submit to Canvas.\n', log_filename);
fprintf('================================================================================\n');

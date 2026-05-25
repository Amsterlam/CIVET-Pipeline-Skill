% CIVET / SurfStat age-analysis template for MATLAB.
%
% Choose one analysis_mode below. This template is intended for group-level
% analyses with multiple observations. It is not for single-subject use.
%
% Supported modes:
%   basic_age            -> ID Age ThicknessLeft ThicknessRight
%   age_plus_group       -> ID Group Age ThicknessLeft ThicknessRight
%   age_gender_interaction -> ID Gender Age ThicknessLeft ThicknessRight
%   quadratic_age        -> ID Age ThicknessLeft ThicknessRight
%   cubic_age            -> ID Age ThicknessLeft ThicknessRight
%
% For repeated-measures / longitudinal age models, use:
%   surfstat_repeated_measures_template.m
% and extend the model with age plus random(id) terms.

clearvars;
close all;

%% User configuration

work_dir = '/absolute/path/to/study';
surfstat_dir = '/absolute/path/to/surfstat';

left_surf = fullfile(work_dir, 'surfstat_models', 'icbm_avg_mid_sym_mc_left.obj');
right_surf = fullfile(work_dir, 'surfstat_models', 'icbm_avg_mid_sym_mc_right.obj');
left_mask_path = fullfile(work_dir, 'surfstat_models', 'icbm_avg_white_sym_mc_mask_left_40962.txt');
right_mask_path = fullfile(work_dir, 'surfstat_models', 'icbm_avg_white_sym_mc_mask_right_40962.txt');
glimfile = fullfile(work_dir, 'study_glim.csv');

analysis_mode = 'basic_age';

% Set to 'years' or 'days' depending on your age column.
age_units = 'years';

% Labels used when analysis_mode needs a categorical term.
group1_label = 'Patient';
group2_label = 'Control';
gender1_label = 'male';
gender2_label = 'female';

if exist(surfstat_dir, 'dir')
    addpath(genpath(surfstat_dir));
end

cd(work_dir);

%% Load surfaces and mask

surf = SurfStatReadSurf({left_surf right_surf});
mask_left = SurfStatReadData({left_mask_path});
mask_right = SurfStatReadData({right_mask_path});
mask = logical([mask_left(1:40962) mask_right(1:40962)]);

%% Read the glimfile and thickness data

switch analysis_mode
    case {'basic_age', 'quadratic_age', 'cubic_age'}
        [id, age, thick_file_left, thick_file_right] = textread( ...
            glimfile, '%s %f %s %s');
        group = [];
        gender = [];
    case 'age_plus_group'
        [id, group, age, thick_file_left, thick_file_right] = textread( ...
            glimfile, '%s %s %f %s %s');
        gender = [];
    case 'age_gender_interaction'
        [id, gender, age, thick_file_left, thick_file_right] = textread( ...
            glimfile, '%s %s %f %s %s');
        group = [];
    otherwise
        error('Unsupported analysis_mode: %s', analysis_mode);
end

Tleft = SurfStatReadData(thick_file_left);
Tright = SurfStatReadData(thick_file_right);
T = [Tleft Tright];

%% Create terms

if strcmpi(age_units, 'days')
    centered_age = (age - mean(age)) / 365.25;
else
    centered_age = age - mean(age);
end
Age = term(centered_age);

if ~isempty(group)
    Group = term(group);
end
if ~isempty(gender)
    Gender = term(gender);
end

%% Sanity plots

figure
SurfStatView(mean(T, 1) .* mask, surf, 'mean cortical thickness');
SurfStatColLim([0.5 5.5]);

figure
SurfStatView(std(T, 0, 1) .* mask, surf, 'std cortical thickness');
SurfStatColLim([0 0.7]);

%% Age models

switch analysis_mode
    case 'basic_age'
        Y = 1 + Age;
        slm = SurfStatLinMod(T, Y, surf);
        slm_age = SurfStatT(slm, -centered_age);

        figure
        SurfStatView(slm_age.t .* mask, surf, 'tmap for -age');
        [pval, peak, clus] = SurfStatP(slm_age, mask);
        figure
        SurfStatView(pval, surf, 'RFT for -age');
        qval = SurfStatQ(slm_age, mask);
        figure
        SurfStatView(qval, surf, 'FDR for -age');

    case 'age_plus_group'
        Y = 1 + Group + Age;
        slm = SurfStatLinMod(T, Y, surf);
        slm_age = SurfStatT(slm, -centered_age);

        figure
        SurfStatView(slm_age.t .* mask, surf, 'tmap for -age, removing group');
        [pval, peak, clus] = SurfStatP(slm_age, mask);
        figure
        SurfStatView(pval, surf, 'RFT for -age, removing group');
        qval = SurfStatQ(slm_age, mask);
        figure
        SurfStatView(qval, surf, 'FDR for -age, removing group');

        slm_group = SurfStatT(slm, Group.(group1_label) - Group.(group2_label));
        figure
        SurfStatView(slm_group.t .* mask, surf, ...
            ['tmap ' group1_label '>' group2_label ', removing age']);

    case 'age_gender_interaction'
        Y = 1 + Age + Gender + Age * Gender;
        slm = SurfStatLinMod(T, Y, surf);
        slm_age = SurfStatT(slm, -centered_age);

        figure
        SurfStatView(slm_age.t .* mask, surf, 'tmap for -age, removing gender');
        [pval, peak, clus] = SurfStatP(slm_age, mask);
        figure
        SurfStatView(pval, surf, 'RFT for -age, removing gender');
        qval = SurfStatQ(slm_age, mask);
        figure
        SurfStatView(qval, surf, 'FDR for -age, removing gender');

        slm_interaction = SurfStatT( ...
            slm, centered_age .* Gender.(gender1_label) - centered_age .* Gender.(gender2_label));
        figure
        SurfStatView(slm_interaction.t .* mask, surf, ...
            ['tmap for age*(' gender1_label '-' gender2_label ')']);

    case 'quadratic_age'
        Y = 1 + Age + Age^2;
        slm = SurfStatLinMod(T, Y, surf);
        slm_quad = SurfStatT(slm, centered_age .^ 2);

        figure
        SurfStatView(slm_quad.t .* mask, surf, 'tmap for age^2');
        [pval, peak, clus] = SurfStatP(slm_quad, mask);
        figure
        SurfStatView(pval, surf, 'RFT for age^2');
        qval = SurfStatQ(slm_quad, mask);
        figure
        SurfStatView(qval, surf, 'FDR for age^2');

    case 'cubic_age'
        Y = (1 + Age)^3;
        slm = SurfStatLinMod(T, Y, surf);
        slm_cubic = SurfStatT(slm, centered_age .^ 3);

        figure
        SurfStatView(slm_cubic.t .* mask, surf, 'tmap for age^3');
        [pval, peak, clus] = SurfStatP(slm_cubic, mask);
        figure
        SurfStatView(pval, surf, 'RFT for age^3');
        qval = SurfStatQ(slm_cubic, mask);
        figure
        SurfStatView(qval, surf, 'FDR for age^3');
end

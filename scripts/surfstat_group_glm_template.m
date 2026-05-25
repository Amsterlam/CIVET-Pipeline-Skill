% CIVET / SurfStat group GLM template for MATLAB.
%
% Expected glimfile columns, space-delimited:
%   ID Group Age ThicknessLeft ThicknessRight
%
% Use this route for multiple observations and between-subject group
% comparisons. If your design includes repeated measures such as Time1/Time2,
% use surfstat_repeated_measures_template.m instead.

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

% Set to 'years' or 'days' depending on your age column.
age_units = 'years';

% Update these labels to match the levels in your glimfile.
group1_label = 'Patient';
group2_label = 'Control';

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

% The variable list here must match the glimfile column order exactly.
[id, group, age, thick_file_left, thick_file_right] = textread( ...
    glimfile, '%s %s %f %s %s');

Tleft = SurfStatReadData(thick_file_left);
Tright = SurfStatReadData(thick_file_right);
T = [Tleft Tright];

%% Create terms

Group = term(group);

if strcmpi(age_units, 'days')
    centered_age = (age - mean(age)) / 365.25;
else
    centered_age = age - mean(age);
end
Age = term(centered_age);

%% Mean and standard-deviation sanity plots

figure
SurfStatView(mean(T, 1) .* mask, surf, 'mean cortical thickness');
SurfStatColLim([0.5 5.5]);

figure
SurfStatView(std(T, 0, 1) .* mask, surf, 'std cortical thickness');
SurfStatColLim([0 0.7]);

%% Group GLM

Y = 1 + Group + Age;
slm = SurfStatLinMod(T, Y, surf);

%% Main effect of group: direction 1

contrast_group_direction1 = Group.(group1_label) - Group.(group2_label);
slm_group_direction1 = SurfStatT(slm, contrast_group_direction1);

figure
SurfStatView(slm_group_direction1.t .* mask, surf, ...
    ['tmap ' group1_label '>' group2_label ', removing age']);

[pval, peak, clus] = SurfStatP(slm_group_direction1, mask);
figure
SurfStatView(pval, surf, ['RFT ' group1_label '>' group2_label ', removing age']);

qval = SurfStatQ(slm_group_direction1, mask);
figure
SurfStatView(qval, surf, ['FDR ' group1_label '>' group2_label ', removing age']);

%% Main effect of group: direction 2

contrast_group_direction2 = Group.(group2_label) - Group.(group1_label);
slm_group_direction2 = SurfStatT(slm, contrast_group_direction2);

figure
SurfStatView(slm_group_direction2.t .* mask, surf, ...
    ['tmap ' group2_label '>' group1_label ', removing age']);

[pval, peak, clus] = SurfStatP(slm_group_direction2, mask);
figure
SurfStatView(pval, surf, ['RFT ' group2_label '>' group1_label ', removing age']);

qval = SurfStatQ(slm_group_direction2, mask);
figure
SurfStatView(qval, surf, ['FDR ' group2_label '>' group1_label ', removing age']);

%% Age effect

slm_age = SurfStatT(slm, -centered_age);

figure
SurfStatView(slm_age.t .* mask, surf, 'tmap for negative age effect, removing group');

[pval, peak, clus] = SurfStatP(slm_age, mask);
figure
SurfStatView(pval, surf, 'RFT map for negative age effect, removing group');

qval = SurfStatQ(slm_age, mask);
figure
SurfStatView(qval, surf, 'FDR map for negative age effect, removing group');

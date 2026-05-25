% CIVET / SurfStat repeated-measures template for MATLAB.
%
% Expected glimfile columns, space-delimited:
%   ID TestTime Group Age ThicknessLeft ThicknessRight
%
% Edit the path section below before running. Use absolute paths for the
% glimfile because textread does not expand "~".
% The variable list inside textread(...) must match the glimfile column
% order exactly, and the number of %s / %f specifiers must equal the
% number of columns.

clearvars;
close all;

%% User configuration

work_dir = '/absolute/path/to/surfstat_workspace';

left_surf = fullfile(work_dir, 'CIVET_2.0_icbm_avg_mid_sym_mc_left.obj');
right_surf = fullfile(work_dir, 'CIVET_2.0_icbm_avg_mid_sym_mc_right.obj');

left_mask_path = fullfile(work_dir, 'CIVET_2.0_mask_left.txt');
right_mask_path = fullfile(work_dir, 'CIVET_2.0_mask_right.txt');

glimfile = '/absolute/path/to/study_glim.csv';

% Set to 40962 for CIVET lores/default data. Use the full mask for hires.
mask_vertices_per_hemi = 40962;

% Set to 'years' or 'days' depending on your age column.
age_units = 'years';

% Update these labels to match the values in your glimfile.
time1_label = 'Time1';
time2_label = 'Time2';
group1_label = 'Experiment';
group2_label = 'Control';

cd(work_dir);

%% Load surfaces and mask

surf = SurfStatReadSurf({left_surf right_surf});

mask_left = SurfStatReadData({left_mask_path});
mask_right = SurfStatReadData({right_mask_path});

if numel(mask_left) ~= mask_vertices_per_hemi
    mask_left = mask_left(1:mask_vertices_per_hemi);
end
if numel(mask_right) ~= mask_vertices_per_hemi
    mask_right = mask_right(1:mask_vertices_per_hemi);
end

mask = logical([mask_left, mask_right]);

%% Read the glimfile and thickness data

[subject_num, testtime, group, age, thick_file_left, thick_file_right] = textread( ...
    glimfile, '%s %s %s %f %s %s');

T1 = SurfStatReadData(thick_file_left);
T2 = SurfStatReadData(thick_file_right);
T3 = [T1 T2];

%% Create terms

SubjectNum = term(subject_num);
TestTime = term(testtime);
Group = term(group);

if strcmpi(age_units, 'days')
    centered_age = (age - mean(age)) / 365.25;
else
    centered_age = age - mean(age);
end
Age = term(centered_age);

time1_idx = strcmp(testtime, time1_label);
time2_idx = strcmp(testtime, time2_label);

%% Mean and standard-deviation sanity checks

figure
SurfStatView(mean(T3, 1) .* mask, surf, 'mean cortical thickness');
SurfStatColLim([0.5, 5.5]);

figure
SurfStatView(std(T3, 0, 1) .* mask, surf, 'std cortical thickness');
SurfStatColLim([0, 0.7]);

if any(time1_idx)
    figure
    SurfStatView(mean(T3(time1_idx, :), 1) .* mask, surf, ...
        ['mean cortical thickness, ' time1_label]);
    SurfStatColLim([0.5, 5.5]);

    figure
    SurfStatView(std(T3(time1_idx, :), 0, 1) .* mask, surf, ...
        ['std cortical thickness, ' time1_label]);
    SurfStatColLim([0, 0.7]);
end

if any(time2_idx)
    figure
    SurfStatView(mean(T3(time2_idx, :), 1) .* mask, surf, ...
        ['mean cortical thickness, ' time2_label]);
    SurfStatColLim([0.5, 5.5]);

    figure
    SurfStatView(std(T3(time2_idx, :), 0, 1) .* mask, surf, ...
        ['std cortical thickness, ' time2_label]);
    SurfStatColLim([0, 0.7]);
end

%% Repeated-measures linear model

Y = 1 + TestTime + Group + Age + random(SubjectNum) + I;

figure
image(Y);

slm = SurfStatLinMod(T3, Y, surf);

%% Main effect of group: direction 1

contrast_group_direction1 = Group.(group1_label) - Group.(group2_label);
slm_group_direction1 = SurfStatT(slm, contrast_group_direction1);

figure
SurfStatView(slm_group_direction1.t .* mask, surf, ...
    ['tmap ' group1_label '>' group2_label ', removing age and test time']);
SurfStatColLim([-3, 3]);

[pval, peak, clus] = SurfStatP(slm_group_direction1, mask);
figure
SurfStatView(pval, surf, ...
    ['RFT ' group1_label '>' group2_label ', removing age and test time']);

qval = SurfStatQ(slm_group_direction1, mask);
figure
SurfStatView(qval, surf, ...
    ['FDR ' group1_label '>' group2_label ', removing age and test time']);

%% Main effect of group: direction 2

contrast_group_direction2 = Group.(group2_label) - Group.(group1_label);
slm_group_direction2 = SurfStatT(slm, contrast_group_direction2);

figure
SurfStatView(slm_group_direction2.t .* mask, surf, ...
    ['tmap ' group2_label '>' group1_label ', removing age and test time']);

[pval, peak, clus] = SurfStatP(slm_group_direction2, mask);
figure
SurfStatView(pval, surf, ...
    ['RFT ' group2_label '>' group1_label ', removing age and test time']);

qval = SurfStatQ(slm_group_direction2, mask);
figure
SurfStatView(qval, surf, ...
    ['FDR ' group2_label '>' group1_label ', removing age and test time']);

%% Main effect of test time: direction 1

contrast_testtime_direction1 = TestTime.(time1_label) - TestTime.(time2_label);
slm_testtime_direction1 = SurfStatT(slm, contrast_testtime_direction1);

figure
SurfStatView(slm_testtime_direction1.t .* mask, surf, ...
    ['tmap ' time1_label '>' time2_label ', removing age and group']);
SurfStatColLim([-4, 4]);

[pval, peak, clus] = SurfStatP(slm_testtime_direction1, mask);
figure
SurfStatView(pval, surf, ...
    ['RFT ' time1_label '>' time2_label ', removing age and group']);

qval = SurfStatQ(slm_testtime_direction1, mask);
figure
SurfStatView(qval, surf, ...
    ['FDR ' time1_label '>' time2_label ', removing age and group']);

%% Main effect of test time: direction 2

contrast_testtime_direction2 = TestTime.(time2_label) - TestTime.(time1_label);
slm_testtime_direction2 = SurfStatT(slm, contrast_testtime_direction2);

figure
SurfStatView(slm_testtime_direction2.t .* mask, surf, ...
    ['tmap ' time2_label '>' time1_label ', removing age and group']);
SurfStatColLim([-4, 4]);

[pval, peak, clus] = SurfStatP(slm_testtime_direction2, mask);
figure
SurfStatView(pval, surf, ...
    ['RFT ' time2_label '>' time1_label ', removing age and group']);

qval = SurfStatQ(slm_testtime_direction2, mask);
figure
SurfStatView(qval, surf, ...
    ['FDR ' time2_label '>' time1_label ', removing age and group']);

%% Example threshold changes

p = '0.02';
[pval, peak, clus] = SurfStatP(slm_group_direction2, mask, str2double(p));
figure
SurfStatView(pval, surf, ['RFT ' group2_label '>' group1_label ', p<' p]);

p = '0.02';
qval = SurfStatQ(slm_group_direction2, mask);
figure
SurfStatView(qval, surf, ['FDR ' group2_label '>' group1_label ', p<' p]);

%% Main negative effect of age

slm_age = SurfStatT(slm, -centered_age);

figure
SurfStatView(slm_age.t .* mask, surf, ...
    'tmap for negative age effect, removing group and test time');

[pval, peak, clus] = SurfStatP(slm_age, mask);
figure
SurfStatView(pval, surf, ...
    'RFT map for negative age effect, removing group and test time');

qval = SurfStatQ(slm_age, mask);
figure
SurfStatView(qval, surf, ...
    'FDR map for negative age effect, removing group and test time');

%% Summary plots

T3_masked = T3(:, mask);
subj_means_collapsed_across_vertices = mean(T3_masked, 2);

if any(time1_idx) && any(time2_idx)
    means = [
        mean(subj_means_collapsed_across_vertices(time1_idx)), ...
        mean(subj_means_collapsed_across_vertices(time2_idx))
    ];
    standarderror = [
        std(subj_means_collapsed_across_vertices(time1_idx)) / sqrt(sum(time1_idx)), ...
        std(subj_means_collapsed_across_vertices(time2_idx)) / sqrt(sum(time2_idx))
    ];

    figure
    hold on
    plot(means, 'bo');
    set(gca, 'XTick', 1:2, 'XTickLabel', {time1_label time2_label});
    errorbar(means, standarderror, 'bo');
    ylabel('Mean Cortical Thickness (mm)');
    xlabel('Test Time');
    title(['Mean Cortical Thickness by Test Time; n=' ...
        num2str(length(subj_means_collapsed_across_vertices))]);
end

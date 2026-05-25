% Reference-style TestTime summary plotting template for the current CIVET project.
%
% This follows the CIVET / SurfStat reference plotting block:
%   - collapse each observation across masked vertices
%   - compute one mean cortical thickness per TestTime level
%   - draw SEM only when a TestTime level has more than one observation
%
% IMPORTANT:
% - The full reference-style mean + SEM interpretation needs multiple rows
%   of observations in the glimfile.
% - If a TestTime level has only one observation, the point can still be
%   plotted, but SEM is not available for that level.
%
% Expected glimfile columns, space-delimited:
%   ID TestTime ThicknessLeft ThicknessRight
%
% Update `glimfile` to a future multi-row TestTime-aware file before using
% this script.

clearvars;
close all;
clc;

%% User configuration

work_dir = '/Users/jaydentong/CIVET_Full_Project/Test';
surfstat_dir = '/Users/jaydentong/CIVET_Full_Project/surfstat';

left_mask_path = fullfile(work_dir, 'surfstat_models', 'icbm_avg_white_sym_mc_mask_left_40962.txt');
right_mask_path = fullfile(work_dir, 'surfstat_models', 'icbm_avg_white_sym_mc_mask_right_40962.txt');
glimfile = fullfile(work_dir, 'Test_glim.csv');
output_png = fullfile(work_dir, 'testtime_mean_cortical_thickness_reference.png');

if exist(surfstat_dir, 'dir')
    addpath(genpath(surfstat_dir));
end

cd(work_dir);

%% Load masks

mask_left = SurfStatReadData({left_mask_path});
mask_right = SurfStatReadData({right_mask_path});

assert(numel(mask_left) == 40962, ...
    'Left mask should have 40962 vertices, got %d', numel(mask_left));
assert(numel(mask_right) == 40962, ...
    'Right mask should have 40962 vertices, got %d', numel(mask_right));

mask = logical([mask_left(:); mask_right(:)])';

%% Read the glimfile

[id, testtime, thick_file_left, thick_file_right] = textread( ...
    glimfile, '%s %s %s %s');

%% Read thickness data

Tleft = SurfStatReadData(thick_file_left);
Tright = SurfStatReadData(thick_file_right);
T3 = [Tleft Tright];

assert(size(T3, 2) == 81924, ...
    'Combined thickness should have 81924 vertices, got %d', size(T3, 2));

%% Collapse across masked vertices, following the reference logic

T3_masked = T3(:, find(mask)); %#ok<FNDSB>
subj_means_collapsed_across_vertices = mean(T3_masked, 2);

time_levels = unique(testtime, 'stable');
means = nan(1, numel(time_levels));
standarderror = nan(1, numel(time_levels));
counts = zeros(1, numel(time_levels));

for i = 1:numel(time_levels)
    idx = strcmp(testtime, time_levels{i});
    counts(i) = nnz(idx);
    means(i) = mean(subj_means_collapsed_across_vertices(idx));
    if counts(i) > 1
        standarderror(i) = std(subj_means_collapsed_across_vertices(idx)) / sqrt(counts(i));
    end
end

%% Plot in the same style as the reference block

fig = figure('Color', 'w', 'Position', [120 120 1000 760]);
ax = axes(fig, 'Position', [0.12 0.20 0.80 0.66]);
hold(ax, 'on');
plot(ax, means, 'bo', 'MarkerFaceColor', 'none', 'LineWidth', 1.5);

for i = 1:numel(time_levels)
    if ~isnan(standarderror(i))
        errorbar(ax, i, means(i), standarderror(i), 'bo', ...
            'CapSize', 10, ...
            'MarkerFaceColor', 'none', ...
            'LineWidth', 1.5);
    end
end

set(ax, 'XTick', 1:numel(time_levels), 'XTickLabel', time_levels);
ylabel(ax, 'Mean Cortical Thickness (mm)');
xlabel(ax, 'Test Time');
box(ax, 'off');
grid(ax, 'on');

title(ax, ['Mean Cortical Thickness by Test Time; n=' ...
    num2str(length(subj_means_collapsed_across_vertices))]);

annotation(fig, 'textbox', [0.14 0.04 0.72 0.05], ...
    'String', 'SEM appears only for TestTime levels with more than one observation.', ...
    'Interpreter', 'none', ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', ...
    'EdgeColor', 'none', ...
    'Color', [0.25 0.25 0.25], ...
    'FontSize', 11);

drawnow;
exportgraphics(fig, output_png, 'Resolution', 150);
close(fig);

fprintf('Saved figure to: %s\n', output_png);
fprintf('TestTime levels: %s\n', strjoin(time_levels', ', '));
fprintf('Counts per TestTime: %s\n', mat2str(counts));

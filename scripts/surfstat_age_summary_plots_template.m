% CIVET / SurfStat age-summary plotting template for MATLAB.
%
% This template is for multi-subject descriptive plots only. It does not
% fit vertex-wise inferential models. Use it when the user wants age
% scatter plots or cohort-level summary figures before or alongside a full
% SurfStat GLM.
%
% Supported glimfile column modes:
%   age_only        -> ID Age ThicknessLeft ThicknessRight
%   age_plus_group  -> ID Group Age ThicknessLeft ThicknessRight
%   age_plus_gender -> ID Gender Age ThicknessLeft ThicknessRight
%
% Expected file delimiter: spaces, even though the file extension is .csv.

clearvars;
close all;
clc;

%% User configuration

work_dir = '/absolute/path/to/study';
surfstat_dir = '/absolute/path/to/surfstat';

left_mask_path = fullfile(work_dir, 'surfstat_models', 'icbm_avg_white_sym_mc_mask_left_40962.txt');
right_mask_path = fullfile(work_dir, 'surfstat_models', 'icbm_avg_white_sym_mc_mask_right_40962.txt');
glimfile = fullfile(work_dir, 'study_glim.csv');

column_mode = 'age_only';
age_units = 'years';
age_bin_width = 5;
output_prefix = fullfile(work_dir, 'age_summary');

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

mask_left = logical(mask_left(:))';
mask_right = logical(mask_right(:))';

%% Read the glimfile

switch column_mode
    case 'age_only'
        [id, age, thick_file_left, thick_file_right] = textread( ...
            glimfile, '%s %f %s %s');
        labels = [];
        label_name = '';
    case 'age_plus_group'
        [id, labels, age, thick_file_left, thick_file_right] = textread( ...
            glimfile, '%s %s %f %s %s');
        label_name = 'group';
    case 'age_plus_gender'
        [id, labels, age, thick_file_left, thick_file_right] = textread( ...
            glimfile, '%s %s %f %s %s');
        label_name = 'gender';
    otherwise
        error('Unsupported column_mode: %s', column_mode);
end

assert(numel(id) >= 2, ...
    'Age summary plots need at least two observations.');
assert(numel(unique(age)) >= 2, ...
    'Age summary plots need variation in the age column.');

if strcmpi(age_units, 'days')
    plot_age = age / 365.25;
    age_label = 'Age (years, converted from days)';
else
    plot_age = age;
    age_label = 'Age (years)';
end

%% Read thickness data and compute subject-level means

Tleft = SurfStatReadData(thick_file_left);
Tright = SurfStatReadData(thick_file_right);

assert(size(Tleft, 2) == 40962, ...
    'Left thickness should have 40962 vertices, got %d', size(Tleft, 2));
assert(size(Tright, 2) == 40962, ...
    'Right thickness should have 40962 vertices, got %d', size(Tright, 2));

left_mean = mean(Tleft(:, mask_left), 2);
right_mean = mean(Tright(:, mask_right), 2);
mean_thickness = mean([Tleft(:, mask_left) Tright(:, mask_right)], 2);

fprintf('Observations: %d\n', numel(id));
fprintf('Age range: %.2f to %.2f\n', min(plot_age), max(plot_age));
fprintf('Mean cortical thickness range: %.4f to %.4f mm\n', ...
    min(mean_thickness), max(mean_thickness));

render_overall_age_scatter(plot_age, mean_thickness, age_label, ...
    [output_prefix '_overall_scatter.png']);
render_age_bin_summary(plot_age, mean_thickness, age_bin_width, age_label, ...
    [output_prefix '_binned_summary.png']);
render_hemisphere_age_scatter(plot_age, left_mean, right_mean, age_label, ...
    [output_prefix '_left_right_scatter.png']);

if ~isempty(labels)
    render_grouped_age_scatter(plot_age, mean_thickness, labels, label_name, ...
        age_label, [output_prefix '_' label_name '_scatter.png']);
end

function render_overall_age_scatter(age, mean_thickness, age_label, output_path)

fig = figure('Color', 'w', 'Position', [80 80 1100 840]);
ax = axes(fig, 'Position', [0.11 0.16 0.82 0.72]);

scatter(ax, age, mean_thickness, 55, ...
    'MarkerFaceColor', [0.20 0.46 0.75], ...
    'MarkerEdgeColor', [0.20 0.46 0.75], ...
    'MarkerFaceAlpha', 0.75, ...
    'MarkerEdgeAlpha', 0.75);
hold(ax, 'on');

coeffs = polyfit(age, mean_thickness, 1);
xfit = linspace(min(age), max(age), 200);
yfit = polyval(coeffs, xfit);
plot(ax, xfit, yfit, '-', 'Color', [0.12 0.20 0.32], 'LineWidth', 2);
hold(ax, 'off');

xlabel(ax, age_label);
ylabel(ax, 'Mean cortical thickness within mask (mm)');
grid(ax, 'on');
box(ax, 'off');

annotation(fig, 'textbox', [0.18 0.01 0.64 0.06], ...
    'String', 'age scatter: overall mean cortical thickness', ...
    'Interpreter', 'none', ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', ...
    'EdgeColor', 'none', ...
    'Color', [0 0 0], ...
    'FontSize', 18, ...
    'FontWeight', 'bold');

drawnow;
exportgraphics(fig, output_path, 'Resolution', 150);
close(fig);

fprintf('Saved figure to: %s\n', output_path);

end

function render_grouped_age_scatter(age, mean_thickness, labels, label_name, age_label, output_path)

fig = figure('Color', 'w', 'Position', [100 100 1100 840]);
ax = axes(fig, 'Position', [0.11 0.16 0.82 0.72]);

categories = unique(labels, 'stable');
colors = lines(max(2, numel(categories)));

hold(ax, 'on');
for i = 1:numel(categories)
    idx = strcmp(labels, categories{i});
    scatter(ax, age(idx), mean_thickness(idx), 55, ...
        'MarkerFaceColor', colors(i, :), ...
        'MarkerEdgeColor', colors(i, :), ...
        'MarkerFaceAlpha', 0.75, ...
        'MarkerEdgeAlpha', 0.75, ...
        'DisplayName', categories{i});

    if nnz(idx) >= 2 && numel(unique(age(idx))) >= 2
        coeffs = polyfit(age(idx), mean_thickness(idx), 1);
        xfit = linspace(min(age(idx)), max(age(idx)), 100);
        yfit = polyval(coeffs, xfit);
        plot(ax, xfit, yfit, '-', ...
            'Color', colors(i, :), ...
            'LineWidth', 2, ...
            'HandleVisibility', 'off');
    end
end
hold(ax, 'off');

xlabel(ax, age_label);
ylabel(ax, 'Mean cortical thickness within mask (mm)');
legend(ax, 'Location', 'best');
grid(ax, 'on');
box(ax, 'off');

annotation(fig, 'textbox', [0.18 0.01 0.64 0.06], ...
    'String', ['age scatter by ' label_name], ...
    'Interpreter', 'none', ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', ...
    'EdgeColor', 'none', ...
    'Color', [0 0 0], ...
    'FontSize', 18, ...
    'FontWeight', 'bold');

drawnow;
exportgraphics(fig, output_path, 'Resolution', 150);
close(fig);

fprintf('Saved figure to: %s\n', output_path);

end

function render_age_bin_summary(age, mean_thickness, age_bin_width, age_label, output_path)

bin_start = floor(min(age) / age_bin_width) * age_bin_width;
bin_end = ceil(max(age) / age_bin_width) * age_bin_width;
if bin_end == bin_start
    bin_end = bin_start + age_bin_width;
end

edges = bin_start:age_bin_width:bin_end;
if numel(edges) < 2
    edges = [bin_start, bin_start + age_bin_width];
end

bin_id = discretize(age, edges);
bin_centers = edges(1:end-1) + diff(edges) / 2;
keep = false(size(bin_centers));
bin_mean = nan(size(bin_centers));
bin_sem = nan(size(bin_centers));

for i = 1:numel(bin_centers)
    idx = bin_id == i;
    if any(idx)
        keep(i) = true;
        bin_mean(i) = mean(mean_thickness(idx));
        bin_sem(i) = std(mean_thickness(idx)) / sqrt(nnz(idx));
    end
end

fig = figure('Color', 'w', 'Position', [120 120 1100 840]);
ax = axes(fig, 'Position', [0.11 0.16 0.82 0.72]);

errorbar(ax, bin_centers(keep), bin_mean(keep), bin_sem(keep), '-o', ...
    'Color', [0.23 0.45 0.72], ...
    'LineWidth', 2, ...
    'MarkerSize', 8, ...
    'MarkerFaceColor', [0.23 0.45 0.72]);

xlabel(ax, age_label);
ylabel(ax, 'Mean cortical thickness within mask (mm)');
grid(ax, 'on');
box(ax, 'off');

annotation(fig, 'textbox', [0.18 0.01 0.64 0.06], ...
    'String', 'age-binned mean cortical thickness +/- SEM', ...
    'Interpreter', 'none', ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', ...
    'EdgeColor', 'none', ...
    'Color', [0 0 0], ...
    'FontSize', 18, ...
    'FontWeight', 'bold');

drawnow;
exportgraphics(fig, output_path, 'Resolution', 150);
close(fig);

fprintf('Saved figure to: %s\n', output_path);

end

function render_hemisphere_age_scatter(age, left_mean, right_mean, age_label, output_path)

fig = figure('Color', 'w', 'Position', [140 140 1100 840]);
ax = axes(fig, 'Position', [0.11 0.16 0.82 0.72]);

hold(ax, 'on');
scatter(ax, age, left_mean, 45, ...
    'MarkerFaceColor', [0.15 0.42 0.80], ...
    'MarkerEdgeColor', [0.15 0.42 0.80], ...
    'MarkerFaceAlpha', 0.70, ...
    'MarkerEdgeAlpha', 0.70, ...
    'DisplayName', 'Left hemisphere');
scatter(ax, age, right_mean, 45, ...
    'MarkerFaceColor', [0.88 0.38 0.18], ...
    'MarkerEdgeColor', [0.88 0.38 0.18], ...
    'MarkerFaceAlpha', 0.70, ...
    'MarkerEdgeAlpha', 0.70, ...
    'DisplayName', 'Right hemisphere');

left_coeffs = polyfit(age, left_mean, 1);
right_coeffs = polyfit(age, right_mean, 1);
xfit = linspace(min(age), max(age), 200);
plot(ax, xfit, polyval(left_coeffs, xfit), '-', ...
    'Color', [0.15 0.42 0.80], ...
    'LineWidth', 2, ...
    'HandleVisibility', 'off');
plot(ax, xfit, polyval(right_coeffs, xfit), '-', ...
    'Color', [0.88 0.38 0.18], ...
    'LineWidth', 2, ...
    'HandleVisibility', 'off');
hold(ax, 'off');

xlabel(ax, age_label);
ylabel(ax, 'Hemisphere mean cortical thickness within mask (mm)');
legend(ax, 'Location', 'best');
grid(ax, 'on');
box(ax, 'off');

annotation(fig, 'textbox', [0.18 0.01 0.64 0.06], ...
    'String', 'age scatter: left and right hemisphere means', ...
    'Interpreter', 'none', ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', ...
    'EdgeColor', 'none', ...
    'Color', [0 0 0], ...
    'FontSize', 18, ...
    'FontWeight', 'bold');

drawnow;
exportgraphics(fig, output_path, 'Resolution', 150);
close(fig);

fprintf('Saved figure to: %s\n', output_path);

end

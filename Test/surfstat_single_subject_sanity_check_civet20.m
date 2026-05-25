clearvars;
close all;
clc;

project_dir = '/Users/jaydentong/CIVET_Full_Project/Test';
surfstat_dir = '/Users/jaydentong/CIVET_Full_Project/surfstat';
resource_dir = fullfile(surfstat_dir, 'CIVET_2.0');

if exist(surfstat_dir, 'dir')
    addpath(genpath(surfstat_dir));
end

cd(project_dir);

glimfile = fullfile(project_dir, 'Test_glim.csv');
left_surf = fullfile(resource_dir, 'CIVET_2.0_icbm_avg_mid_sym_mc_left.obj');
right_surf = fullfile(resource_dir, 'CIVET_2.0_icbm_avg_mid_sym_mc_right.obj');
left_mask_path = fullfile(resource_dir, 'CIVET_2.0_mask_left.txt');
right_mask_path = fullfile(resource_dir, 'CIVET_2.0_mask_right.txt');
output_png = fullfile(project_dir, 'single_subject_thickness_sanity_00100_civet20.png');
mean_masked_png = fullfile(project_dir, 'mean_cortical_thickness_00100_civet20.png');
std_masked_png = fullfile(project_dir, 'std_cortical_thickness_00100_civet20.png');
mean_unmasked_png = fullfile(project_dir, 'mean_cortical_thickness_unmasked_00100_civet20.png');
histogram_png = fullfile(project_dir, 'thickness_histogram_00100_civet20.png');
left_right_png = fullfile(project_dir, 'left_right_mean_comparison_00100_civet20.png');
time1_summary_png = fullfile(project_dir, 'mean_cortical_thickness_time1_00100_civet20.png');

assert(exist(glimfile, 'file') == 2, 'Missing glimfile: %s', glimfile);
assert(exist(left_surf, 'file') == 2, 'Missing left surface: %s', left_surf);
assert(exist(right_surf, 'file') == 2, 'Missing right surface: %s', right_surf);
assert(exist(left_mask_path, 'file') == 2, 'Missing left mask: %s', left_mask_path);
assert(exist(right_mask_path, 'file') == 2, 'Missing right mask: %s', right_mask_path);

surf = SurfStatReadSurf({left_surf right_surf});

mask_left = SurfStatReadData({left_mask_path});
mask_right = SurfStatReadData({right_mask_path});

% The standard CIVET_2.0 pack provides hires left/right masks.
% For lores thickness data, keep the first 40962 vertices per hemisphere.
assert(numel(mask_left) >= 40962, 'Left mask should have at least 40962 vertices, got %d', numel(mask_left));
assert(numel(mask_right) >= 40962, 'Right mask should have at least 40962 vertices, got %d', numel(mask_right));

mask_left = mask_left(1:40962);
mask_right = mask_right(1:40962);

mask_left = logical(mask_left(:))';
mask_right = logical(mask_right(:))';
mask = [mask_left, mask_right];

[subject_id, thick_file_left, thick_file_right] = textread(glimfile, '%s %s %s');

assert(numel(subject_id) == 1, 'This sanity check expects exactly one subject row.');

Tleft = SurfStatReadData(thick_file_left);
Tright = SurfStatReadData(thick_file_right);

assert(size(Tleft, 1) == 1, 'Expected one left thickness row, got %d', size(Tleft, 1));
assert(size(Tright, 1) == 1, 'Expected one right thickness row, got %d', size(Tright, 1));
assert(size(Tleft, 2) == 40962, 'Left thickness should have 40962 vertices, got %d', size(Tleft, 2));
assert(size(Tright, 2) == 40962, 'Right thickness should have 40962 vertices, got %d', size(Tright, 2));

T = [Tleft Tright];
T_masked = T;
T_masked(~mask) = 0;
mean_masked = mean(T, 1) .* mask;
std_masked = std(T, 0, 1) .* mask;
mean_unmasked = mean(T, 1);
left_values = Tleft(mask_left);
right_values = Tright(mask_right);
left_mean = mean(left_values);
right_mean = mean(right_values);
subject_mean_within_mask = mean(T(mask));

fprintf('Subject: %s\n', subject_id{1});
fprintf('Surface/mask pack: %s\n', resource_dir);
fprintf('Left vertices: %d\n', size(Tleft, 2));
fprintf('Right vertices: %d\n', size(Tright, 2));
fprintf('Mask vertices retained: %d / %d\n', nnz(mask), numel(mask));
fprintf('Mean thickness within mask: %.4f mm\n', mean(T(mask)));
fprintf('Std thickness within mask: %.4f mm\n', std(T(mask)));
fprintf('Min thickness within mask: %.4f mm\n', min(T(mask)));
fprintf('Max thickness within mask: %.4f mm\n', max(T(mask)));
fprintf('Left mean thickness within mask: %.4f mm\n', left_mean);
fprintf('Right mean thickness within mask: %.4f mm\n', right_mean);

render_surfstat_map(T_masked, surf, [0.5 5.5], ...
    sprintf('Thickness sanity: %s', subject_id{1}), output_png);
fprintf('Saved figure to: %s\n', output_png);

render_surfstat_map(mean_masked, surf, [0.5 5.5], ...
    'mean cortical thickness', mean_masked_png);
fprintf('Saved figure to: %s\n', mean_masked_png);

render_surfstat_map(std_masked, surf, [0 0.7], ...
    'std cortical thickness', std_masked_png);
fprintf('Saved figure to: %s\n', std_masked_png);

render_surfstat_map(mean_unmasked, surf, [0.5 5.5], ...
    'unmasked mean cortical thickness', mean_unmasked_png);
fprintf('Saved figure to: %s\n', mean_unmasked_png);

render_histogram(left_values, right_values, subject_id{1}, histogram_png);
fprintf('Saved figure to: %s\n', histogram_png);

render_left_right_mean_plot(left_mean, right_mean, subject_id{1}, left_right_png);
fprintf('Saved figure to: %s\n', left_right_png);

render_single_timepoint_summary_plot(subject_mean_within_mask, 'Time1', subject_id{1}, time1_summary_png);
fprintf('Saved figure to: %s\n', time1_summary_png);

function render_surfstat_map(map_data, surf, color_limits, caption_text, output_path)

fig = figure('Color', 'w', 'Name', caption_text, 'Position', [80 80 1200 920]);
SurfStatView(map_data, surf, '');
SurfStatColLim(color_limits);

annotation(fig, 'textbox', [0.18 0.01 0.64 0.06], ...
    'String', caption_text, ...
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

end

function render_single_timepoint_summary_plot(mean_value, time_label, subject_label, output_path)

fig = figure('Color', 'w', ...
    'Name', ['Mean cortical thickness by test time: ' subject_label], ...
    'Position', [120 120 1000 760]);

ax = axes(fig, 'Position', [0.12 0.22 0.80 0.62]);
plot(ax, 1, mean_value, 'bo', ...
    'MarkerSize', 10, ...
    'MarkerFaceColor', 'none', ...
    'LineWidth', 1.5);

y_padding = 0.05;
xlim(ax, [0.5 1.5]);
ylim(ax, [mean_value - y_padding, mean_value + y_padding]);
set(ax, 'XTick', 1, 'XTickLabel', {time_label});
xlabel(ax, 'Test Time');
ylabel(ax, 'Mean Cortical Thickness (mm)');
grid(ax, 'on');
box(ax, 'off');

text(ax, 1, mean_value + 0.01, sprintf('%.3f', mean_value), ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'bottom', ...
    'FontSize', 12);

annotation(fig, 'textbox', [0.16 0.08 0.68 0.06], ...
    'String', ['Mean Cortical Thickness by Test Time; n=1'], ...
    'Interpreter', 'none', ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', ...
    'EdgeColor', 'none', ...
    'Color', [0 0 0], ...
    'FontSize', 18, ...
    'FontWeight', 'bold');

annotation(fig, 'textbox', [0.14 0.02 0.72 0.04], ...
    'String', 'single-subject point plot only; across-observation SEM is not available for n=1', ...
    'Interpreter', 'none', ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', ...
    'EdgeColor', 'none', ...
    'Color', [0.25 0.25 0.25], ...
    'FontSize', 11);

drawnow;
exportgraphics(fig, output_path, 'Resolution', 150);
close(fig);

end

function render_histogram(left_values, right_values, subject_label, output_path)

all_values = [left_values(:); right_values(:)];
edge_start = floor(min(all_values) * 10) / 10;
edge_end = ceil(max(all_values) * 10) / 10;
edges = linspace(edge_start, edge_end, 36);

fig = figure('Color', 'w', ...
    'Name', ['Thickness histogram: ' subject_label], ...
    'Position', [80 80 1200 900]);

ax = axes(fig, 'Position', [0.11 0.16 0.83 0.73]);
hold(ax, 'on');
histogram(ax, left_values, edges, ...
    'Normalization', 'probability', ...
    'FaceColor', [0.15 0.42 0.80], ...
    'FaceAlpha', 0.45, ...
    'EdgeColor', 'none', ...
    'DisplayName', 'Left hemisphere');
histogram(ax, right_values, edges, ...
    'Normalization', 'probability', ...
    'FaceColor', [0.88 0.38 0.18], ...
    'FaceAlpha', 0.45, ...
    'EdgeColor', 'none', ...
    'DisplayName', 'Right hemisphere');
hold(ax, 'off');

xlabel(ax, 'Thickness (mm)');
ylabel(ax, 'Probability');
legend(ax, 'Location', 'northeast');
grid(ax, 'on');
box(ax, 'off');

annotation(fig, 'textbox', [0.18 0.01 0.64 0.06], ...
    'String', ['thickness histogram: ' subject_label], ...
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

end

function render_left_right_mean_plot(left_mean, right_mean, subject_label, output_path)

means = [left_mean right_mean];
y_span = max(means) - min(means);
y_padding = max(0.05, 0.25 * y_span);
y_limits = [min(means) - y_padding, max(means) + y_padding];

fig = figure('Color', 'w', ...
    'Name', ['Left/right mean comparison: ' subject_label], ...
    'Position', [120 120 1000 760]);

ax = axes(fig, 'Position', [0.12 0.16 0.80 0.72]);
plot(ax, [1 2], means, '-o', ...
    'Color', [0.23 0.45 0.72], ...
    'LineWidth', 2, ...
    'MarkerSize', 10, ...
    'MarkerFaceColor', [0.23 0.45 0.72]);
xlim(ax, [0.75 2.25]);
ylim(ax, y_limits);
set(ax, 'XTick', [1 2], 'XTickLabel', {'Left', 'Right'});
ylabel(ax, 'Mean cortical thickness (mm)');
grid(ax, 'on');
box(ax, 'off');

y_limit_span = y_limits(2) - y_limits(1);
text(ax, 1, left_mean + 0.03 * y_limit_span, sprintf('%.3f', left_mean), ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'bottom', ...
    'FontSize', 12);
text(ax, 2, right_mean + 0.03 * y_limit_span, sprintf('%.3f', right_mean), ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'bottom', ...
    'FontSize', 12);

annotation(fig, 'textbox', [0.18 0.01 0.64 0.06], ...
    'String', ['left/right mean comparison: ' subject_label], ...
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

end

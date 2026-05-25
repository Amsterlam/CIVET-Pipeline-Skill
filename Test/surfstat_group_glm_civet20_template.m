% CIVET 2.0/2.1 SurfStat group GLM template for vertex-wise thickness analysis.
%
% Expected space-delimited glimfile columns:
%   ID Group Age ThicknessLeft ThicknessRight
%
% This template is for multiple independent observations. For repeated scans
% from the same subject, use a repeated-measures model with random(ID) + I.

clearvars;
close all;
clc;

%% User configuration

project_dir = '/Users/jaydentong/CIVET_Full_Project/Test';
surfstat_dir = '/Users/jaydentong/CIVET_Full_Project/surfstat';
resource_dir = fullfile(surfstat_dir, 'CIVET_2.0');

% Replace this with a multi-row, space-delimited glimfile before running.
glimfile = fullfile(project_dir, 'study_group_glim.csv');

% Update these labels to match the Group values in the glimfile.
group1_label = 'Patient';
group2_label = 'Control';

% Set to 'years' or 'days' depending on the Age column.
age_units = 'years';

output_dir = fullfile(project_dir, 'vertex_stats_outputs');
if exist(output_dir, 'dir') ~= 7
    mkdir(output_dir);
end

if exist(surfstat_dir, 'dir') == 7
    addpath(genpath(surfstat_dir));
end

cd(project_dir);

%% CIVET 2.0 surface and mask resources

left_surf = fullfile(resource_dir, 'CIVET_2.0_icbm_avg_mid_sym_mc_left.obj');
right_surf = fullfile(resource_dir, 'CIVET_2.0_icbm_avg_mid_sym_mc_right.obj');
left_mask_path = fullfile(resource_dir, 'CIVET_2.0_mask_left.txt');
right_mask_path = fullfile(resource_dir, 'CIVET_2.0_mask_right.txt');

assert(exist(glimfile, 'file') == 2, 'Missing glimfile: %s', glimfile);
assert(exist(left_surf, 'file') == 2, 'Missing left surface: %s', left_surf);
assert(exist(right_surf, 'file') == 2, 'Missing right surface: %s', right_surf);
assert(exist(left_mask_path, 'file') == 2, 'Missing left mask: %s', left_mask_path);
assert(exist(right_mask_path, 'file') == 2, 'Missing right mask: %s', right_mask_path);

surf = SurfStatReadSurf({left_surf right_surf});

mask_left = SurfStatReadData({left_mask_path});
mask_right = SurfStatReadData({right_mask_path});
assert(numel(mask_left) >= 40962, 'Left mask has fewer than 40962 vertices.');
assert(numel(mask_right) >= 40962, 'Right mask has fewer than 40962 vertices.');

mask_left = logical(mask_left(1:40962));
mask_right = logical(mask_right(1:40962));
mask = [mask_left(:)' mask_right(:)'];

%% Read design table and thickness data

fid = fopen(glimfile, 'r');
assert(fid ~= -1, 'Could not open glimfile: %s', glimfile);
cleanup_fid = onCleanup(@() fclose(fid));
columns = textscan(fid, '%s %s %f %s %s', ...
    'Delimiter', ' ', ...
    'MultipleDelimsAsOne', true, ...
    'CommentStyle', '#');

id = columns{1};
group = columns{2};
age = columns{3};
thick_file_left = columns{4};
thick_file_right = columns{5};

assert(numel(id) >= 2, 'Vertex-wise GLM needs at least two observations.');
assert(numel(unique(group)) >= 2, 'Group contrast needs at least two groups.');
assert(numel(unique(id)) == numel(id), ...
    'Repeated IDs detected. Use a repeated-measures template instead.');

Tleft = SurfStatReadData(thick_file_left);
Tright = SurfStatReadData(thick_file_right);

assert(size(Tleft, 2) == 40962, 'Left thickness must have 40962 vertices.');
assert(size(Tright, 2) == 40962, 'Right thickness must have 40962 vertices.');
assert(size(Tleft, 1) == numel(id), 'Left thickness rows do not match glimfile rows.');
assert(size(Tright, 1) == numel(id), 'Right thickness rows do not match glimfile rows.');

T = [Tleft Tright];

%% Create model terms

Group = term(group);

if strcmpi(age_units, 'days')
    centered_age = (age - mean(age)) / 365.25;
else
    centered_age = age - mean(age);
end
Age = term(centered_age);

model = 1 + Group + Age;
slm = SurfStatLinMod(T, model, surf);

%% Sanity maps

write_surfstat_png(mean(T, 1) .* mask, surf, [0.5 5.5], ...
    'Mean cortical thickness', fullfile(output_dir, 'mean_cortical_thickness.png'));
write_surfstat_png(std(T, 0, 1) .* mask, surf, [0 0.7], ...
    'Std cortical thickness', fullfile(output_dir, 'std_cortical_thickness.png'));

%% Group direction 1: group1 > group2, controlling for age

contrast_group_1 = Group.(group1_label) - Group.(group2_label);
slm_group_1 = SurfStatT(slm, contrast_group_1);

write_surfstat_png(slm_group_1.t .* mask, surf, [-6 6], ...
    [group1_label ' > ' group2_label ', controlling for age'], ...
    fullfile(output_dir, ['tmap_' group1_label '_gt_' group2_label '.png']));

[pval_group_1, peak_group_1, clus_group_1] = SurfStatP(slm_group_1, mask);
qval_group_1 = SurfStatQ(slm_group_1, mask);

save(fullfile(output_dir, ['stats_' group1_label '_gt_' group2_label '.mat']), ...
    'slm_group_1', 'pval_group_1', 'peak_group_1', 'clus_group_1', 'qval_group_1');

%% Group direction 2: group2 > group1, controlling for age

contrast_group_2 = Group.(group2_label) - Group.(group1_label);
slm_group_2 = SurfStatT(slm, contrast_group_2);

write_surfstat_png(slm_group_2.t .* mask, surf, [-6 6], ...
    [group2_label ' > ' group1_label ', controlling for age'], ...
    fullfile(output_dir, ['tmap_' group2_label '_gt_' group1_label '.png']));

[pval_group_2, peak_group_2, clus_group_2] = SurfStatP(slm_group_2, mask);
qval_group_2 = SurfStatQ(slm_group_2, mask);

save(fullfile(output_dir, ['stats_' group2_label '_gt_' group1_label '.mat']), ...
    'slm_group_2', 'pval_group_2', 'peak_group_2', 'clus_group_2', 'qval_group_2');

%% Negative age effect, controlling for group

slm_age_negative = SurfStatT(slm, -centered_age);

write_surfstat_png(slm_age_negative.t .* mask, surf, [-6 6], ...
    'Negative age effect, controlling for group', ...
    fullfile(output_dir, 'tmap_negative_age_effect.png'));

[pval_age_negative, peak_age_negative, clus_age_negative] = SurfStatP(slm_age_negative, mask);
qval_age_negative = SurfStatQ(slm_age_negative, mask);

save(fullfile(output_dir, 'stats_negative_age_effect.mat'), ...
    'slm_age_negative', 'pval_age_negative', 'peak_age_negative', ...
    'clus_age_negative', 'qval_age_negative');

fprintf('Vertex-wise group GLM finished. Outputs: %s\n', output_dir);

function write_surfstat_png(map_data, surf, color_limits, title_text, output_path)

fig = figure('Color', 'w', 'Name', title_text, 'Position', [80 80 1200 920]);
SurfStatView(map_data, surf, '');
SurfStatColLim(color_limits);

annotation(fig, 'textbox', [0.14 0.01 0.72 0.06], ...
    'String', title_text, ...
    'Interpreter', 'none', ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', ...
    'EdgeColor', 'none', ...
    'Color', [0 0 0], ...
    'FontSize', 16, ...
    'FontWeight', 'bold');

drawnow;
exportgraphics(fig, output_path, 'Resolution', 150);
close(fig);

end

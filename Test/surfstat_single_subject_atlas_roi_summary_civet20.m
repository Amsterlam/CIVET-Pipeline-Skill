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
left_mask_path = fullfile(resource_dir, 'CIVET_2.0_mask_left.txt');
right_mask_path = fullfile(resource_dir, 'CIVET_2.0_mask_right.txt');

lobes_left_path = fullfile(resource_dir, 'CIVET_2.0_lobes_left.txt');
lobes_right_path = fullfile(resource_dir, 'CIVET_2.0_lobes_right.txt');
lobes_labels_path = fullfile(resource_dir, 'CIVET_2.0_lobes_labels.txt');

aal_left_path = fullfile(resource_dir, 'CIVET_2.0_AAL_left.txt');
aal_right_path = fullfile(resource_dir, 'CIVET_2.0_AAL_right.txt');
aal_labels_path = fullfile(resource_dir, 'CIVET_2.0_AAL_labels.txt');

dkt_left_path = fullfile(resource_dir, 'CIVET_2.0_DKT_left.txt');
dkt_right_path = fullfile(resource_dir, 'CIVET_2.0_DKT_right.txt');
dkt_labels_path = fullfile(resource_dir, 'CIVET_2.0_DKT_labels.txt');

lobes_csv = fullfile(project_dir, 'atlas_roi_mean_thickness_00100_lobes_civet20.csv');
aal_csv = fullfile(project_dir, 'atlas_roi_mean_thickness_00100_AAL_civet20.csv');
dkt_csv = fullfile(project_dir, 'atlas_roi_mean_thickness_00100_DKT_civet20.csv');
lobes_png = fullfile(project_dir, 'atlas_roi_mean_thickness_00100_lobes_civet20.png');

assert(exist(glimfile, 'file') == 2, 'Missing glimfile: %s', glimfile);

[subject_id, thick_file_left, thick_file_right] = textread(glimfile, '%s %s %s');
assert(numel(subject_id) == 1, 'This script expects exactly one subject row.');

Tleft = SurfStatReadData(thick_file_left);
Tright = SurfStatReadData(thick_file_right);
assert(size(Tleft, 2) == 40962, 'Left thickness should have 40962 vertices, got %d', size(Tleft, 2));
assert(size(Tright, 2) == 40962, 'Right thickness should have 40962 vertices, got %d', size(Tright, 2));

mask_left = load_lores_vector(left_mask_path);
mask_right = load_lores_vector(right_mask_path);
mask = logical([mask_left(:)' mask_right(:)']);
T = [Tleft Tright];

lobes_atlas = [load_lores_vector(lobes_left_path) load_lores_vector(lobes_right_path)];
aal_atlas = [load_lores_vector(aal_left_path) load_lores_vector(aal_right_path)];
dkt_atlas = [load_lores_vector(dkt_left_path) load_lores_vector(dkt_right_path)];

lobes_labels = parse_label_file(lobes_labels_path);
aal_labels = parse_label_file(aal_labels_path);
dkt_labels = parse_label_file(dkt_labels_path);

lobes_table = summarize_atlas(T, mask, lobes_atlas, lobes_labels, 'lobes');
aal_table = summarize_atlas(T, mask, aal_atlas, aal_labels, 'AAL');
dkt_table = summarize_atlas(T, mask, dkt_atlas, dkt_labels, 'DKT');

writetable(lobes_table, lobes_csv);
writetable(aal_table, aal_csv);
writetable(dkt_table, dkt_csv);

render_lobes_bar(lobes_table, subject_id{1}, lobes_png);

fprintf('Subject: %s\n', subject_id{1});
fprintf('Saved lobes ROI table to: %s\n', lobes_csv);
fprintf('Saved AAL ROI table to: %s\n', aal_csv);
fprintf('Saved DKT ROI table to: %s\n', dkt_csv);
fprintf('Saved lobes ROI figure to: %s\n', lobes_png);

function values = load_lores_vector(file_path)
values = SurfStatReadData({file_path});
assert(numel(values) >= 40962, 'Expected at least 40962 values in %s, got %d', file_path, numel(values));
values = values(1:40962);
values = values(:)';
end

function label_table = parse_label_file(file_path)
lines = splitlines(string(fileread(file_path)));
numbers = [];
labels = strings(0, 1);

for i = 1:numel(lines)
    line = strtrim(lines(i));
    if line == "" || startsWith(lower(line), "number")
        continue;
    end

    token_match = regexp(char(line), '^(\d+)\s+(.*)$', 'tokens', 'once');
    if isempty(token_match)
        continue;
    end

    numbers(end + 1, 1) = str2double(token_match{1}); %#ok<AGROW>
    labels(end + 1, 1) = strtrim(string(token_match{2})); %#ok<AGROW>
end

label_table = table(numbers, labels, 'VariableNames', {'LabelValue', 'LabelText'});
end

function summary_table = summarize_atlas(T, mask, atlas_values, label_table, atlas_name)
unique_labels = unique(atlas_values(:));
unique_labels = unique_labels(unique_labels > 0);

label_value = [];
label_text = strings(0, 1);
mean_thickness_mm = [];
n_vertices = [];

for i = 1:numel(unique_labels)
    this_label = unique_labels(i);
    roi_index = mask & atlas_values == this_label;
    if ~any(roi_index)
        continue;
    end

    label_value(end + 1, 1) = this_label; %#ok<AGROW>
    match_idx = find(label_table.LabelValue == this_label, 1);
    if isempty(match_idx)
        label_text(end + 1, 1) = "Unlabeled"; %#ok<AGROW>
    else
        label_text(end + 1, 1) = label_table.LabelText(match_idx); %#ok<AGROW>
    end
    mean_thickness_mm(end + 1, 1) = mean(T(roi_index)); %#ok<AGROW>
    n_vertices(end + 1, 1) = nnz(roi_index); %#ok<AGROW>
end

summary_table = table( ...
    repmat(string(atlas_name), numel(label_value), 1), ...
    label_value, ...
    label_text, ...
    mean_thickness_mm, ...
    n_vertices, ...
    'VariableNames', {'Atlas', 'LabelValue', 'LabelText', 'MeanThicknessMM', 'MaskedVertexCount'});

summary_table = sortrows(summary_table, 'MeanThicknessMM', 'descend');
end

function render_lobes_bar(lobes_table, subject_label, output_path)
fig = figure('Color', 'w', ...
    'Name', ['Lobes ROI mean thickness: ' subject_label], ...
    'Position', [100 100 1400 900]);

ax = axes(fig, 'Position', [0.09 0.23 0.88 0.65]);
bar(ax, lobes_table.MeanThicknessMM, 'FaceColor', [0.25 0.47 0.76]);
set(ax, 'XTick', 1:height(lobes_table), 'XTickLabel', cellstr(lobes_table.LabelText));
xtickangle(ax, 30);
ylabel(ax, 'Mean cortical thickness (mm)');
grid(ax, 'on');
box(ax, 'off');

annotation(fig, 'textbox', [0.15 0.04 0.70 0.06], ...
    'String', ['lobes ROI mean cortical thickness: ' subject_label], ...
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

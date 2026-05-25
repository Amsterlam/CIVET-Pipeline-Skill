function varargout = whitebg(varargin)
% Compatibility shim for older SurfStat code on newer MATLAB releases.
%
% SurfStat calls whitebg(gcf, background), but newer MATLAB versions no
% longer accept that signature. This local wrapper keeps that call working
% for figure rendering in the current project folder.

if nargin == 0
    fig = gcf;
    bg = [1 1 1];
elseif nargin == 1
    if ishghandle(varargin{1}, 'figure')
        fig = varargin{1};
        bg = [1 1 1];
    else
        fig = gcf;
        bg = normalize_background(varargin{1});
    end
else
    fig = varargin{1};
    bg = normalize_background(varargin{2});
end

if ~ishghandle(fig, 'figure')
    error('whitebg:InvalidFigure', 'First argument must be a figure handle.');
end

set(fig, 'Color', bg);

axes_handles = findall(fig, 'Type', 'axes');
for idx = 1:numel(axes_handles)
    ax = axes_handles(idx);
    set(ax, 'Color', bg);
    if mean(bg) < 0.5
        set(ax, 'XColor', [1 1 1], 'YColor', [1 1 1], 'ZColor', [1 1 1]);
    else
        set(ax, 'XColor', [0 0 0], 'YColor', [0 0 0], 'ZColor', [0 0 0]);
    end
end

if nargout > 0
    varargout{1} = bg;
end

end

function bg = normalize_background(value)

if ischar(value) || isstring(value)
    switch lower(char(value))
        case {'w', 'white'}
            bg = [1 1 1];
        case {'k', 'black'}
            bg = [0 0 0];
        otherwise
            bg = [1 1 1];
    end
elseif isnumeric(value) && numel(value) == 3
    bg = double(value(:))';
else
    bg = [1 1 1];
end

end

function draw_points(Z, labels, center, half_span, margin, axis_names, plot_title, file)
% Draws a single 2-D scatter plot and saves it as a PNG file.
%
% Input
%   Z          : coordinates to plot (number of points x 2)
%   labels     : class labels of the points (two classes)
%   center     : center of the plot [x, y]
%   half_span  : distance from the center to the edges [horizontal, vertical]
%   margin     : margin at the edges
%   axis_names : axis names, e.g., {'x_1', 'x_2'}
%   plot_title : plot title
%   file       : name of the output PNG file
% Output
%   none (saves a PNG file)

fig = figure('Color', 'w', 'Position', [100 100 1100 800], 'Visible', 'off');
layout = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile(layout, 1);

colors = [17 113 190; 221 84 0] / 255;   % Blue, Orange
gscatter(Z(:, 1), Z(:, 2), labels, colors);
legend(ax, 'off');
grid(ax, 'on');
box(ax, 'on');
ax.FontSize = 10;
ax.XTickLabel = {};
ax.YTickLabel = {};
xlabel(ax, axis_names{1}, 'FontSize', 13.2);
ylabel(ax, axis_names{2}, 'FontSize', 13.2);
title(ax, plot_title, 'FontSize', 15, 'FontWeight', 'normal');

% Use the same scale on both axes while filling the plot area.
drawnow;
box_size = getpixelposition(ax);
ratio = box_size(3) / box_size(4);
half_width = max(half_span(1) + margin, (half_span(2) + margin) * ratio);
half_height = half_width / ratio;
axis(ax, 'equal');
xlim(ax, center(1) + [-half_width, half_width]);
ylim(ax, center(2) + [-half_height, half_height]);

exportgraphics(ax, file, 'Resolution', 300, 'Padding', 18);
close(fig);
fprintf('Saved %s\n', file);
end

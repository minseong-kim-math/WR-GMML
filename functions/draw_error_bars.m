function draw_error_bars(accuracy, data_names, method_names, colors, file)
% Plots the classification error of each method as a bar chart.
% Bars show the mean error over the three splits, and black lines show the
% minimum and maximum.
%
% Input
%   accuracy     : accuracy (%), array of size (datasets x methods x splits);
%                  NaN is shown as N/A
%   data_names   : dataset names (cell array)
%   method_names : method names (cell array)
%   colors       : bar colors (number of methods x 3, RGB values between 0 and 1)
%   file         : name of the output PNG file
% Output
%   none (saves a PNG file)

error_rate = 100 - accuracy;        % num(datasets) x num(methods) x splits
mean_error = mean(error_rate, 3);   % num(datasets) x num(methods) x 1
min_error = min(error_rate, [], 3); % num(datasets) x num(methods) x 1
max_error = max(error_rate, [], 3); % num(datasets) x num(methods) x 1

fig = figure('Color', 'w', 'Position', [60 60 1640 780]);
ax = axes(fig, 'Position', [0.084 0.19 0.895 0.66]);
bars = bar(ax, mean_error, 'grouped', 'BarWidth', 0.86);
hold(ax, 'on');
drawnow;   % Force MATLAB to compute the bar positions (XEndPoints).
for m = 1:length(method_names)
    bars(m).FaceColor = colors(m, :);
    x = bars(m).XEndPoints';
    y = mean_error(:, m);
    errorbar(ax, x, y, y - min_error(:, m), max_error(:, m) - y, ...
        'k', 'LineStyle', 'none', 'LineWidth', 1.4, 'CapSize', 10);

    missing = find(isnan(y));
    for i = 1:length(missing)
        text(ax, x(missing(i)), 1, 'N/A', 'Color', 'r', 'Rotation', 90, ...
            'FontSize', 15, 'FontWeight', 'bold');
    end
end
hold(ax, 'off');

top = 5 * ceil((max(max_error(:)) + 3) / 5);   % Round the upper limit of the y-axis up to a multiple of 5.
xlim(ax, [0.5, length(data_names) + 0.5]);
ylim(ax, [0, top]);
yticks(ax, 0:5:top);
xticks(ax, 1:length(data_names));
xticklabels(ax, data_names);
xtickangle(ax, 0);
ax.FontName = 'Arial';
ax.FontSize = 15;
ax.XAxis.FontWeight = 'bold';
ax.LineWidth = 1.2;
grid(ax, 'on');
box(ax, 'on');
ylabel(ax, 'Classification error (%)', 'FontSize', 18, 'FontWeight', 'bold');
legend(bars, method_names, 'Location', 'northoutside', 'Orientation', 'horizontal', ...
    'NumColumns', length(method_names), 'FontSize', 14, 'FontWeight', 'bold');

exportgraphics(fig, file, 'Resolution', 240);
fprintf('Saved %s\n', file);
end

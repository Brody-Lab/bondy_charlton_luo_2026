function stats = plot_trilinear_summary(rows)
% Fig 7m: the drop time and drop duration from the trilinear fits, one row per DV, as
% median, IQR (25th-75th percentiles) and Tukey whiskers across bootstrap resamples.
%
% Drop time     = (x1 + x2) / 2   (midpoint of the middle segment)
% Drop duration = (x2 - x1)       (duration of the middle segment)

% rows: struct array, one entry per DV, with fields
%   label, color, tri_params (nboot, 6): [m1 m2 m3 x1 x2 y0] of each resample (fitTrilinear)
% stats: table, one row per DV: median and IQR width of the drop time and drop duration

% ----- settings --------------------------------------------------------
drop_range = [-0.4, 0.3];
dur_range  = [0.01, 0.7];   % log scale -> needs a positive lower bound
dur_ticks  = [0.01, 0.1, 0.5];
colors     = UBT.colors;
nTc_color  = colors.nTc;
nr         = numel(rows);
stats = table('Size',[nr 5],'VariableTypes',["string" repmat("double",1,4)],'VariableNames', ...
    {'row','drop_time_median','drop_time_IQR_width','duration_median','duration_IQR_width'});

% ----- figure ----------------------------------------------------------
f  = figure('Units', 'inches', 'Position', [1 1 2.0 0.55+0.115*nr], ...   % 10 rows give the printed size in the Cell manuscript
            'Name', 'Trilinear fit parameter summary');
tl = tiledlayout(1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
tl.OuterPosition = [0.18 0 0.82 1];   % room on the left for the row names
ax_drop = nexttile; hold on;
ax_dur  = nexttile; hold on;
for i = 1:nr
    x1     = rows(i).tri_params(:, 4);
    x2     = rows(i).tri_params(:, 5);
    drop_t = (x1 + x2) / 2;
    dur    =  x2 - x1;
    draw_box_row(ax_drop, drop_t, i, rows(i).color);
    draw_box_row(ax_dur,  dur,    i, rows(i).color);
    text(ax_drop, drop_range(1), i, sprintf('\\bf\\color[rgb]{%.3f,%.3f,%.3f}%s', rows(i).color, rows(i).label), ...
         'HorizontalAlignment', 'right', 'Interpreter', 'tex');
    stats(i,:) = {rows(i).label, median(drop_t,'omitnan'), iqr(drop_t), median(dur,'omitnan'), iqr(dur)};
end

% ---- drop time panel
xline(ax_drop, 0, '--', 'Color', nTc_color, 'LineWidth', 1);
set(ax_drop, 'XLim', drop_range, 'YLim', [0.5, nr + 0.5], 'YDir', 'reverse', ...
             'YTick', 1:nr, 'YColor', 'none', ...   % no y axis line; row names as text
             'XTick', -0.2:0.2:0.2, 'Box', 'off');
xlabel(ax_drop, sprintf('Time since {\\color[rgb]{%f,%f,%f}nTc} (s)', nTc_color));
title(ax_drop, 'Drop time', 'FontWeight', 'normal');

% ---- drop duration panel
xline(ax_dur, dur_ticks, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 0.5);
set(ax_dur, 'XLim', dur_range, 'YLim', [0.5, nr + 0.5], 'YDir', 'reverse', ...
            'YTick', 1:nr, 'YColor', 'none', ...    % shares the row names with the drop-time panel
            'XScale', 'log', 'XTick', dur_ticks, 'XTickLabel', string(dur_ticks), 'XTickLabelRotation', 0, 'Box', 'off');
xlabel(ax_dur, 'Time (s)');
title(ax_dur, 'Drop duration', 'FontWeight', 'normal');

style_panel(6);
set(findobj(f,'type','text'),'fontsize',7); % row names
end

% ----- helper ----------------------------------------------------------
function draw_box_row(ax, x, y, col)
% Horizontal box-and-whisker glyph at row y:
%   IQR box (thick line) from q1 to q3, vertical line at the median,
%   and Tukey whiskers (thinner line, no end caps) extending to the
%   most extreme sample within [q1 - 1.5*IQR, q3 + 1.5*IQR].
    x   = x(~isnan(x));
    q1  = prctile(x, 25);
    med = median(x);
    q3  = prctile(x, 75);
    inWhisker = x(x >= q1 - 1.5 * (q3 - q1) & x <= q3 + 1.5 * (q3 - q1));
    if isempty(inWhisker)
        wlo = q1; whi = q3;
    else
        wlo = min(inWhisker);
        whi = max(inWhisker);
    end

    % whiskers: thin line, no caps
    line(ax, [wlo, q1], [y, y], 'Color', col, 'LineWidth', 0.5);
    line(ax, [q3, whi], [y, y], 'Color', col, 'LineWidth', 0.5);

    % IQR box: thick line
    line(ax, [q1, q3], [y, y], 'Color', col, 'LineWidth', 2.5);

    % median: vertical tick line
    halfH = 0.25;
    line(ax, [med, med], [y - halfH, y + halfH], 'Color', col, 'LineWidth', 1);
end

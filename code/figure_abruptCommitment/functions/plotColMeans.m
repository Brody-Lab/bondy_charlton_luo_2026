function plotColMeans(rows, x)
% Fig 7k: the column means over click time (mean +/- s.d. across bootstrap resamples) and
% their trilinear fits, one row per DV, each row with its own y axis from 0 to 0.1.

% rows: struct array, one entry per DV, with fields
%   label, color, col_mean (nboot, ntimes_click), tl_mean (Trilinear fit to the mean curve)
% x: (1, ntimes_click) click times relative to nTc

colors = UBT.colors;
nTc_color = colors.nTc;
nr = numel(rows);
factor = 0.13; % vertical spacing between rows
ax_w = 1.1; % axes size in inches; 10 rows give the printed size in the Cell manuscript
ax_h = 2.55*((nr-1)*factor+0.15)/(9*factor+0.15);
t_fine = linspace(min(x),max(x),400);
tick = 0.02*(max(x)-min(x))/ax_w; % a 0.02 inch tick, in x units

figure('units','inches','position',[1 1 1.9 ax_h+0.85]);
h_names = gobjects(1,nr); h_ticks = gobjects(2,nr);
for i = 1:nr
    off = (nr-i)*factor; hold on
    y = mean(rows(i).col_mean) + off;
    s = std(rows(i).col_mean);
    line([-1 1],[1 1].*off,'color','k','linewidth',0.5); % zero line of this row
    patch([x fliplr(x)],[y-s fliplr(y+s)],rows(i).color,'FaceAlpha',0.2,'EdgeColor','none');
    plot(x,y,'color',rows(i).color,'LineWidth',1);
    h_fit = plot(t_fine,off+rows(i).tl_mean.evaluate(t_fine),'--','color',[0.5 0.5 0.5],'LineWidth',0.75);
    breaks = [rows(i).tl_mean.x1 rows(i).tl_mean.x2]; % trilinear breakpoints
    scatter(breaks,off+rows(i).tl_mean.evaluate(breaks),10,[0.5 0.5 0.5],'filled','MarkerFaceAlpha',0.7);
    % this row's own y axis
    line(min(x)*[1 1],off+[0 0.1],'color','k','linewidth',0.5,'clipping','off');
    line(min(x)-[0 tick;0 tick]',off+[0 0;0.1 0.1]','color','k','linewidth',0.5,'clipping','off');
    h_ticks(:,i) = text(min(x)-[2 2]*tick,off+[0 0.1],{'0','0.1'},'horizontalalignment','right','verticalalignment','middle');
    h_names(i) = text(min(x)-0.12,off+0.05,rows(i).label,'color',rows(i).color,'fontweight','bold','horizontalalignment','right','verticalalignment','middle');
end
set(gca,'ycolor','none'); % the y axes are drawn per row above
set(gca,'xlim',[min(x),max(x)],'xtick',-0.4:0.2:0.2,'ylim',[-0.03 (nr-1)*factor+0.12],'units','inches','position',[0.55 0.3 ax_w ax_h]);
shade_after_nTc(nTc_color);
xlabel(sprintf('Time of clicks since {\\color[rgb]{%f,%f,%f}nTc} (s)',nTc_color));
lgd = legend([plot(NaN,NaN,'k','LineWidth',1) h_fit],{'data','trilinear fit'},'box','off','orientation','horizontal','location','northoutside');
title(lgd,'Average Clicks/DV Correlation','fontweight','normal');
lgd.ItemTokenSize = [12 18];
set(gca,'position',[0.55 0.3 ax_w ax_h]); % the legend shrinks the axes; restore their size
style_panel(6);
set(gca,'fontsize',5); % x ticks
set(h_ticks,'fontsize',5); % per-row y ticks
set(h_names,'fontsize',7); % row names
end

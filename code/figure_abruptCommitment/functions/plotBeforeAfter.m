function stats = plotBeforeAfter(rows, x)
% Fig 7l: the column mean averaged over click times before nTc against the average at or
% after nTc, one point per DV (mean +/- s.d. across bootstrap resamples).

% rows: struct array, one entry per DV, with fields label, color, col_mean (nboot, ntimes_click)
% x: (1, ntimes_click) click times relative to nTc
% stats: table, one row per DV: before, after, reduction (1 - after/before) and
%   two-sided bootstrap p-values (before vs after, paired across resamples; after vs 0)

colors = UBT.colors;
nTc_str = sprintf('{\\color[rgb]{%f,%f,%f}nTc}',colors.nTc);
nr = numel(rows);
stats = table('Size',[nr 6],'VariableTypes',["string" repmat("double",1,5)],'VariableNames', ...
    {'row','before','after','reduction','p_before_vs_after','p_after_vs_0'});

figure('units','inches','position',[1 1 1.6 1.5]); % printed size in the Cell manuscript
for i = nr:-1:1
    before_boots = mean(rows(i).col_mean(:,x<0),2,'omitnan');
    after_boots = mean(rows(i).col_mean(:,x>=0),2,'omitnan');
    nans = isnan(after_boots) | isnan(before_boots);
    after_boots = after_boots(~nans);
    before_boots = before_boots(~nans);
    errorbar(mean(before_boots),mean(after_boots),std(after_boots),std(after_boots),std(before_boots),std(before_boots),'CapSize',eps,'color',rows(i).color,'LineWidth',0.5,'Marker','.','MarkerSize',10);hold on
    stats(i,:) = {rows(i).label, mean(before_boots), mean(after_boots), 1-mean(after_boots)/mean(before_boots), ...
        empirical_p(0,before_boots-after_boots,'both'), empirical_p(0,after_boots,'both')};
end
plot([-0.025 0.1],[-0.025 0.1],'k--','linewidth',0.5);
xline(0,'k--','linewidth',0.5);yline(0,'k--','linewidth',0.5);
box off;
set(gca,'ylim',[-0.025 0.1],'ytick',[0 0.1],'xtick',[0 0.1],'xlim',[-0.025 0.1],'units','inches','position',[0.5 0.42 0.83 0.83]);
xlabel({['{\bfpre-}{\bf' nTc_str '} Clicks /'],'DV Correlation'});
ylabel({['{\bfpost-}{\bf' nTc_str '} Clicks /'],'DV Correlation'});
style_panel(6);
end

% Fig 7j-m. Uses `output` (make_dv_corr_data_fig_abruptCommitment.m) and
% `trilinear_params`, `tl_means` (trilinear_fits/trilinear_fits.m).
fig_path=fileparts(which(mfilename));
addpath(fullfile(fig_path,'functions'),fullfile(fig_path,'trilinear_fits'));
%make_dv_corr_data_fig_abruptCommitment;
%trilinear_fits;
regions = DV.get_brain_regions;
region_idx = regions=="M1"; % example region
x = output(1).click_times;
color{1}=ones(1,3)*0;
color{2} = ones(1,3)*0.7;
color{3}=ones(1,3)*0.9;
cbar = common.customcolormap([ 0 0.5 1 ], cellstr(cellfun(@rgb2hex,color)),15);
cbar_long = common.customcolormap([0 0.5  1], cellstr(cellfun(@rgb2hex,color)),500);
% colored labels, as in the Cell manuscript
colors = UBT.colors;
nTc_color = colors.nTc;
M1_color = uberphys.get_brain_region_colors("M1");
nTc_str = sprintf('{\\color[rgb]{%f,%f,%f}nTc}',nTc_color);
M1_str = sprintf('{\\color[rgb]{%f,%f,%f}M1}',M1_color(1:3));

% Fig 7j, laid out as in the Cell manuscript: curves for each click time, their
% column means, a vertical color key (top), and the column means over time (bottom)
figure('units','inches','position',[1 1 2.4 2.1]); % printed size in the Cell manuscript
axes('units','inches','position',[0.5 1.3 1.13 0.58]);
colororder(cbar);
plot(output(region_idx).src_times,output(region_idx).src,'linewidth',1);hold on
set(gca,'xlim',[0,max(output(2).src_times)],'xtick',0:0.2:0.6);
xlabel(['Time of {\bf' M1_str '} DV after click (s)']);
box off;
ylabel({['Clicks / ' M1_str ' DV'],'Correlation'});
line(get(gca,'xlim'),[0 0],'color','k','linestyle','--','linewidth',0.5);
set(gca,'ylim',[-0.05 0.125],'ytick',[0 0.1]);
axes('units','inches','position',[1.7 1.3 0.08 0.58]);
colororder(cbar);
for k=1:15
    plot(ones(1,1),mean(output(region_idx).col_mean(:,k)),'.','MarkerSize',12);hold on;
end
set(gca,'ylim',[-0.05 0.125]);
axis off;
axes('units','inches','position',[1.9 1.33 0.07 0.52]); % color key: click time, top to bottom
imagesc((1:15)');colormap(gca,cbar);hold on
line([0 1.5],[1 1]*find(x==0),'color',nTc_color,'linewidth',1);
axis off; % labels as text, no box (as printed)
text([1 1],[-0.5 16.5],{num2str(x(1)),num2str(x(end))},'horizontalalignment','center');
text(3.5,8,['Time of clicks since ' nTc_str ' (s)'],'rotation',90,'horizontalalignment','center');

axes('units','inches','position',[0.5 0.33 1.4 0.67]);
z = zeros(size(x));
y=mean(output(region_idx).col_mean,1);
s=std(output(region_idx).col_mean,0,1); % s.d. across bootstrap resamples
col = x;  % This is the color, vary with x in this case.
for i=1:numel(x)
    errorbar(x(i),y(i),s(i),'color',cbar(i,:),'LineWidth',1.5,'CapSize',eps,'Marker','.','MarkerSize',18);hold on
end
surface([x;x],[y;y],[z;z],[col;col],...
        'facecol','no',...
        'edgecol','interp',...
        'linew',1.5);
imagesc(x,[-0.0988 -0.0862],[x;x]); % color strip under the data (same colormap)
colormap(gca,cbar_long);
set(gca,'xlim',[-0.425 0.325],'xtick',-0.4:0.2:0.2,'ylim',[-0.105 0.125],'ytick',[0 0.1],'clim',[min(x) max(x)]);
shade_after_nTc(nTc_color);
line(get(gca,'xlim'),[0 0],'color','k','linestyle','--','linewidth',0.5);
text(-0.35,-0.032,sprintf('n=%d sessions',output(region_idx).n_sessions));box off;
xlabel(['Time of clicks since ' nTc_str ' (s)']);
ylabel({'Average Clicks /',[M1_str ' DV Correlation']});
style_panel(6);
common.savefig(gcf,fullfile(fig_path,'fig_abruptCommitment_ij'));


% color key of the click times
figure('position',[1000 1165 573 73]);
imagesc(1:15);colormap(cbar);axis equal;axis off;box off;
common.savefig(gcf,fullfile(fig_path,'fig_abruptCommitment_cbar'));


% Fig 7k-m: one row per region
clear rows
for i=1:numel(regions)
    c = uberphys.get_brain_region_colors(regions(i));
    rows(i) = struct('label',replace(regions(i),"BLA","BLA+"),'color',c(1:3),'col_mean',output(i).col_mean, ...
        'tl_mean',tl_means(i),'tri_params',squeeze(trilinear_params(i,:,:)));
end

plotColMeans(rows,x);
common.savefig(gcf,fullfile(fig_path,'fig_abruptCommitment_k'));

stats = plotBeforeAfter(rows,x);
common.savefig(gcf,fullfile(fig_path,'fig_abruptCommitment_l'));
% reduction after nTc (1 - after/before) and p-values, per region and across regions
disp(stats);
fprintf('Mean reduction across regions: %.0f +/- %.0f%% s.e.\n',100*mean(stats.reduction),100*std(stats.reduction)/sqrt(height(stats)));

plot_trilinear_summary(rows);
common.savefig(gcf,fullfile(fig_path,'fig_abruptCommitment_m'));

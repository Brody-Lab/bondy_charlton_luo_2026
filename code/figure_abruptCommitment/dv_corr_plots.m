fig_path=fileparts(which(mfilename));
params.thre_trial = 1200;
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
labels = replace(regions,"BLA","BLA+");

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
y_lower = output(region_idx).col_mean_lower';
y_upper = output(region_idx).col_mean_upper';
col = x;  % This is the color, vary with x in this case.
for i=1:numel(x)
    errorbar(x(i),y(i),y(i) - y_lower(i),y_upper(i) - y(i),'color',cbar(i,:),'LineWidth',1.5,'CapSize',eps,'Marker','.','MarkerSize',18);hold on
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
text(-0.35,-0.032,sprintf('n=%d sessions',max(sess_idx)));box off;
xlabel(['Time of clicks since ' nTc_str ' (s)']);
ylabel({'Average Clicks /',[M1_str ' DV Correlation']});
style_panel(6);
common.savefig(gcf,fullfile(fig_path,'fig_abruptCommitment_ij'));


%three diff ways of plotting
%figure;for i=1:10;colororder(redblue(15)*0.8);for k=1:15;if k<9;offset=0;else;offset=0.2;end;plot(ones(1,1)*i+offset,output(i).col_mean(k)./nanmean(output(i).col_mean(1:8)),'.','MarkerSize',20);hold on;end;end


figure('units','inches','position',[1 1 1.9 3.4]); % printed size in the Cell manuscript
factor=0.13; % vertical spacing between regions
for i=1:10
z = zeros(size(x));
y=mean(output(i).col_mean) + (10-i)*factor;hold on
line([-1 1],[1 1].*(10-i)*factor,'color','k','linewidth',0.5);
text(min(x)-0.12,(10-i)*factor+0.04,labels(i),'color',uberphys.get_brain_region_colors(regions(i)),'fontweight','bold','horizontalalignment','right');
y_lower = output(i).col_mean_lower + (10-i)*factor;
y_upper = output(i).col_mean_upper + (10-i)*factor;
col = x;  % This is the color, vary with x in this case.
shadedErrorBar(x,y,[y-y_lower;y_upper-y],{'color',uberphys.get_brain_region_colors(regions(i)),'LineWidth',1});
for  k=1:numel(x)
    %scatter(x(k),y(k),'marker','o','markerfacecolor',cbar(k,:),'markeredgecolor','none');
end
h_fit = plot(t_fine,(10-i)*factor+tl_means(i).evaluate(t_fine),'--','color',[0.5 0.5 0.5],'LineWidth',0.75);
breaks = [tl_means(i).x1 tl_means(i).x2]; % trilinear breakpoints
plot(breaks,(10-i)*factor+tl_means(i).evaluate(breaks),'o','markerfacecolor',[0.5 0.5 0.5],'markeredgecolor','none','markersize',3);
% surface([x;x],[y;y],[z;z],[col;col],...
%         'facecol','no',...
%         'edgecol','interp',...
%         'linew',2);
end
set(gca,'ytick',reshape((0:9)*factor + [0;0.1],1,[]),'yticklabel',repmat({'0','0.1'},1,10)); % 0 and 0.1 for each region
colormap(cbar);
set(gca,'xlim',[min(x),max(x)],'xtick',-0.4:0.2:0.2,'ylim',[-0.03 9*factor+0.12],'units','inches','position',[0.55 0.3 1.1 2.55]);
shade_after_nTc(nTc_color);
xlabel(['Time of clicks since ' nTc_str ' (s)']);
lgd = legend([plot(NaN,NaN,'k','LineWidth',1) h_fit],{'data','trilinear fit'},'box','off','orientation','horizontal','location','northoutside');
title(lgd,'Average Clicks/DV Correlation','fontweight','normal');
lgd.ItemTokenSize = [12 18];
set(gca,'position',[0.55 0.3 1.1 2.55]); % the legend shrinks the axes; restore their size
style_panel(6);
set(gca,'fontsize',5); % per-region ticks
set(findobj(gca,'type','text'),'fontsize',7); % region names
common.savefig(gcf,fullfile(fig_path,'fig_abruptCommitment_k'));

for i=1:10
    img(i,:) = squeeze(mean(output(i).col_mean))';
end
figure;h=imagesc(x,1:10,img);colormap(bone);
grid on;set(gca,'ytick',1:10,'yticklabel',regions);
set(gca,'xlim',[min(x)-0.025,max(x)+0.025]);
set(gca,'ylim',[0.5 10.5]);
xlabel('Time relative to nTc (s)');
uberphys.color_tick_labels;
grid off;box off;
colorbar();
%set(gca,'clim',[-0.25 1.25]);
set(gca,'clim',[-0.025 0.1]);
set(h,'AlphaData',~isnan(img));
set(gca,'ydir','reverse');



figure('position',[1000 1165 573 73]);
imagesc(1:15);colormap(cbar);axis equal;axis off;box off;

common.savefig(gcf,fullfile(fig_path,'fig_abruptCommitment_cbar'));

figure('units','inches','position',[1 1 1.6 1.5]); % printed size in the Cell manuscript
avg_output=output;
for i=1:10;
    avg_output(i).col_mean = mean(output(i).col_mean);
end
for i=10:-1:1
    before_boots = nanmean(output(i).col_mean(:,1:max(col_before_idx)),2);
    after_boots = nanmean(output(i).col_mean(:,(max(col_before_idx)+1):end),2);
    nans = isnan(after_boots) | isnan(before_boots);
    after_boots = after_boots(~nans);
    before_boots = before_boots(~nans);    
    fold(i) = mean(after_boots)./mean(before_boots);
    p_after(i)=empirical_p(0,after_boots,'both'); % after vs 0
    p_paired(i)=empirical_p(0,before_boots-after_boots,'both'); % before vs after, paired across resamples
    %errorbar([1 2]+i,[mean(before_boots) mean(after_boots)],[std(before_boots) std(after_boots)],'CapSize',eps,'color',uberphys.get_brain_region_colors(regions(i)),'Marker','.','MarkerSize',30,'LineWidth',2);hold on
    errorbar(mean(before_boots),mean(after_boots),std(after_boots),std(after_boots),std(before_boots),std(before_boots),'CapSize',eps,'color',uberphys.get_brain_region_colors(regions(i)),'LineWidth',0.5,'Marker','.','MarkerSize',10);hold on
end
plot([-0.025 0.1],[-0.025 0.1],'k--','linewidth',0.5);
xline(0,'k--','linewidth',0.5);yline(0,'k--','linewidth',0.5);
box off;
set(gca,'ylim',[-0.025 0.1],'ytick',[0 0.1],'xtick',[0 0.1],'xlim',[-0.025 0.1],'units','inches','position',[0.5 0.42 0.83 0.83]);
xlabel({['{\bfpre-}{\bf' nTc_str '} Clicks /'],'DV Correlation'});
ylabel({['{\bfpost-}{\bf' nTc_str '} Clicks /'],'DV Correlation'});
style_panel(6);
common.savefig(gcf,fullfile(fig_path,'fig_abruptCommitment_l'));
% reduction after nTc (1 - after/before) and p-values, per region and across regions
disp(table(regions',1-fold',p_paired',p_after','VariableNames',{'region','reduction','p_before_vs_after','p_after_vs_0'}));
fprintf('Mean reduction across regions: %.0f +/- %.0f%% s.e.\n',100*mean(1-fold),100*std(1-fold)/sqrt(numel(fold)));


plot_trilinear_summary;
style_panel(6);
set(findobj(gcf,'type','text'),'fontsize',7); % region names
common.savefig(gcf,fullfile(fig_path,'fig_abruptCommitment_m'));


function shade_after_nTc(nTc_color)
% grey background after nTc and a dashed line at nTc
yl = get(gca,'ylim'); xl = get(gca,'xlim');
h = patch([0 xl(2) xl(2) 0],yl([1 1 2 2]),[0.9 0.9 0.9],'edgecolor','none');
uistack(h,'bottom');
xline(0,'--','color',nTc_color,'LineWidth',1);
set(gca,'layer','top');
end


function style_panel(fontsize)
% text and axis line sizes as printed in the Cell manuscript (6 pt text, 0.5 pt axes)
set(findall(gcf,'-property','FontSize'),'FontSize',fontsize);
set(findall(gcf,'type','axes'),'LineWidth',0.5,'TickLength',[0.02 0.02],'TickDir','out');
end

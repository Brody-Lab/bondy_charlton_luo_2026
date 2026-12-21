function shade_after_nTc(nTc_color)
% grey background after nTc and a dashed line at nTc
yl = get(gca,'ylim'); xl = get(gca,'xlim');
h = patch([0 xl(2) xl(2) 0],yl([1 1 2 2]),[0.9 0.9 0.9],'edgecolor','none');
uistack(h,'bottom');
xline(0,'--','color',nTc_color,'LineWidth',1);
set(gca,'layer','top');
end

function style_panel(fontsize)
% text and axis line sizes as printed in the Cell manuscript (6 pt text, 0.5 pt axes)
set(findall(gcf,'-property','FontSize'),'FontSize',fontsize);
set(findall(gcf,'type','axes'),'LineWidth',0.5,'TickLength',[0.02 0.02],'TickDir','out');
end

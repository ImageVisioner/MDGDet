function changeFrame(fig,index)
% Show both full frames without changing pixel values or display limits.
ui = fig.UserData;
n = numel(ui.names);
k = min(n,max(1,index));
ui.slider.Value = k;
ui.header.String = sprintf('MDGDet     /     %s      ·      第 %d / %d 帧',ui.names{k},k,n);
ui.img(1).CData = ui.D(:,:,k);
ui.img(2).CData = ui.T(:,:,k);
end

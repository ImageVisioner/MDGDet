function showResults(D,T,names)
% Show the grayscale input on the left and the response from Eq. (8) on
% the right. Each panel uses fixed display limits across the sequence.
n = numel(names);
screen = get(groot,'ScreenSize');
w = min([1200,0.92*screen(3),1.75*0.84*screen(4)]);
h = round(w/1.75);
fig = figure('Name','MDGDet','NumberTitle','off','Color','w', ...
    'WindowStyle','normal','MenuBar','none','ToolBar','none', ...
    'Units','pixels','Position',[max(1,(screen(3)-w)/2) max(1,(screen(4)-h)/2) w h], ...
    'Tag','MDGDetViewer','Visible','off','WindowKeyPressFcn',@keyPress);
colormap(fig,gray(256));
font = 'Microsoft YaHei';
ink = [0.08 0.16 0.24];
labels = {'原始灰度帧','MDGDet 目标响应 T（正值显示）'};
img = gobjects(1,2);
for j = 1:2
    ax = axes('Parent',fig,'Position',[.022+(j-1)*.49 .135 .466 .66]);
    if j == 1
        img(j) = imshow(D(:,:,1),[0 255],'Parent',ax,'InitialMagnification','fit');
    else
        img(j) = imshow(T(:,:,1),[0 max(max(T(:)),eps)],'Parent',ax,'InitialMagnification','fit');
    end
    title(ax,labels{j},'FontName',font,'FontSize',12,'Color',ink);
end
header = uicontrol(fig,'Style','text','Units','normalized','Position',[.01 .896 .98 .074], ...
    'FontName',font,'FontWeight','bold','FontSize',14,'BackgroundColor','w','ForegroundColor',ink);
uicontrol(fig,'Style','pushbutton','Units','normalized','Position',[.025 .03 .11 .056], ...
    'String','上一帧','FontName',font,'FontSize',11,'Callback',@(~,~) stepFrame(fig,-1));
uicontrol(fig,'Style','pushbutton','Units','normalized','Position',[.865 .03 .11 .056], ...
    'String','下一帧','FontName',font,'FontSize',11,'Callback',@(~,~) stepFrame(fig,1));
slider = uicontrol(fig,'Style','slider','Units','normalized','Position',[.16 .043 .68 .032], ...
    'Min',1,'Max',n,'Value',1,'SliderStep',[1 min(5,n-1)]/(n-1), ...
    'Callback',@(src,~) changeFrame(fig,round(src.Value)));
ui.D = D;
ui.T = T;
ui.names = names;
ui.img = img;
ui.slider = slider;
ui.header = header;
fig.UserData = ui;
changeFrame(fig,1);
fig.Visible = 'on';
figure(fig);
drawnow;
end

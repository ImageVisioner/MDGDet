function keyPress(fig,event)
    switch event.Key
        case 'leftarrow',  stepFrame(fig,-1);
        case 'rightarrow', stepFrame(fig,1);
    end
end

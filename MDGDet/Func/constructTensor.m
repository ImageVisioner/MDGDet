function [D, names] = constructTensor(source)
%CONSTRUCTTENSOR Stack the infrared sequence as D(:,:,k) = I_k (Fig. 2b).
if isnumeric(source)
    validateattributes(source,{'numeric'},{'nonempty','real','finite'});
    if ndims(source)==4 && size(source,3)==3
        D = zeros(size(source,1),size(source,2),size(source,4));
        for k = 1:size(source,4)
            D(:,:,k) = im2gray(source(:,:,:,k));
        end
    else
        D = double(source);
    end
    assert(ndims(D)==3 && size(D,3)>=2, 'MDGDet:Sequence', ...
        'Use M x N x F grayscale frames or M x N x 3 x F RGB frames.');
    names = cellstr(compose('Frame %d',1:size(D,3)));
    return
end
sequenceDir = source;
assert(isfolder(sequenceDir),'MDGDet:Sequence','Sequence folder not found.');
files = dir(sequenceDir);
names = {files(~[files.isdir]).name};
names = sort(names(endsWith(names, {'.jpg','.jpeg','.bmp','.png','.tif','.tiff'}, ...
    'IgnoreCase',true)));
assert(numel(names) >= 2, 'MDGDet:Sequence', ...
    'Expected at least two image frames in %s.', sequenceDir);

% Handle both IR_47_00014.jpg and unpadded filenames such as 2.bmp, 10.bmp.
numbers = regexp(names, '\d+(?=\.[^.]+$)', 'match', 'once');
if all(~cellfun(@isempty,numbers))
    [~, order] = sort(str2double(numbers));
    names = names(order);
end
for k = 1:numel(names)
    frame = im2gray(imread(fullfile(sequenceDir,names{k})));
    if k == 1
        [m,n] = size(frame);
        D = zeros(m,n,numel(names));
    end
    assert(isequal(size(frame),[m n]), 'MDGDet:FrameSize', ...
        'Frame dimensions differ: %s',names{k});
    D(:,:,k) = double(frame);
end
end

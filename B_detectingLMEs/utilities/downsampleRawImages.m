


scale = 0.6;

path_name = 'D:\data_berlin\test_2\A_rawImagesTiff_xyres0.20_zres0.75';

files = dir([path_name filesep '**\*.tif']);

res = [0.2 0.2 0.75];

for ii=1:length(files)
    
    im = read3Dim([files(ii).folder filesep files(ii).name]);
    
    im_crop = imresize3(im,scale);
    
    new_vox_size = res/scale;
    
    imwrite(squeeze(im_crop(:,:,1)),[files(ii).folder filesep files(ii).name(1:end-4) '.tif'],'tiff');
    for jj=2:size(im_crop,3)
        imwrite(squeeze(im_crop(:,:,jj)),[files(ii).folder filesep files(ii).name(1:end-4) '.tif'],'tiff','WriteMode','append');
    end
    
end
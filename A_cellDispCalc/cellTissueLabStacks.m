
clear; close all; clc;

%Define folder with the data. Every time point must be in a separate .tif
%file indexed with a timepoint number in its title. THERE CANNOT BE ANY
%OTHER NUMBER IN THE TITLE OF THE FILES OTHER THAN THE TIME POINT NUMBER!!!h

data_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\ControlForTissueSpecificity\Exp20230523';
%data_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\Verapamil_Basel\AfterVerap';
%data_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\Morphogenesis_exp\Exp20241203\MatYbmpY_72hpBMP_10minRecord';
%data_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\CaCages\Exp20241122_gcampAndNTD\Exp20241122_gcampWell_StimulationsComp';
%data_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\Cytoskeleton_inhibitions_tif';
%data_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\Inhibitors\Exp20230523\exp1\series0_xyres1.42';
%data_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\WTandNTdefects\July2023';

% Define where you want to store the results: full path or 'same', to make
% it the same as the input file (it will create a fodler called 'disps'
% within the input file's folder

output_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\ControlForTissueSpecificity';
%output_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\Verapamil_DisplCalcul_Basel';
%output_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\MorphogenesisExp';
%output_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\CalciumCages';
%output_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\CytoskeletonInhibitionsDispl';
%output_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\Inhibitors'; 
%output_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\WTandNTdefects';

%Define the spatial resolution of the image (in um)
res = [1.135 1.135]; %if they are 3D stacks, please use a vector of length 3. If it is 2D, use one of length 2
%%% it's 1.41 if zoom is 0.8 because 1453um / 1024 = 1.41
%%% it's 1.135 if zoom is 1 because 1162.5um / 1024 = 1.135

%Define the reference time point (integer > 0 !!!)
%Use a number for a specific index. Example: ref_tp = 1;
%Use a string for doing sequential displacement measurement with a given
%interval. Example ref_tp = '5'; Means that the displacements will be
%measured with respect to 5 time points before. The displacements of the first 5 time points
%will be set to zero.
ref_tp = '7';
%ref_tp = 1; %for calcium cages stimulations


%Choose a slice range to register
slice_range = [1]; %leave empty for all

%Define if you want to store displacements only or also registeredImage
%(useful when the dataset is huge, to reduce space)
flag_onlydisps = true;

%Define the channel for displacement calculations
channel_name = 'ch2'; % example: 'ch1', 'ch2'



%% CODE
files = dir([data_path filesep '**\tp1_' channel_name '.tif']);


%Check what the reference must be
if isa(ref_tp,'double')
    %We register everything with respect to a sole reference time point
    strategy = 'dir';
else
    %We register everything with respect to a moving previous time point
    strategy = 'seq';
end

%THIS IS JUST BECAUSE OF THE PROBLEMS THAT i HAD, THIS SHOULD BE REMOVED
%FOR OTHER DATASETS!!!!!!!!!
indices_to_analyze = 1:length(files);
% indices_to_remove = [];
% 
% for fff=1:length(files)
%     tmp = strsplit(files(fff).folder,filesep);
%     tmp2 = strsplit(tmp{end},'_');
%     
%     if      and(strcmp(tmp{end-2},'2APBdata'),(strcmp(tmp{end-1},'exp1')|strcmp(tmp{end-1},'exp2')|...
%             strcmp(tmp{end-1},'exp3')|strcmp(tmp{end-1},'exp6')|strcmp(tmp{end-1},'exp9')|...
%             strcmp(tmp{end-1},'exp10')|strcmp(tmp{end-1},'exp11')|strcmp(tmp{end-1},'exp12')|...
%             strcmp(tmp{end-1},'exp20')|strcmp(tmp{end-1},'exp21')|strcmp(tmp{end-1},'exp22')|...
%             strcmp(tmp2{1},'series0'))) || ...
%             ...
%             strcmp(tmp{end-2},'Exp20230514') || ...
%             ...            
%             and(strcmp(tmp{end-2},'exp20230518'),strcmp(tmp2{1},'series0'))
%         
%         indices_to_remove = [indices_to_remove;fff];
%     end
% end
% indices_to_analyze(indices_to_remove) = [];

for fff = indices_to_analyze 
    
    %Get metadata
    tmp = strsplit(files(fff).folder,filesep);
    disp(['Analyzing ' tmp{end-2} ' - ' tmp{end-1} ' - ' tmp{end} '...']);
    
    
    if strcmp(output_path,'same')
        %Define an output folder where the results will be stored
        save_path = [files(fff).folder filesep 'disps'];
    else
        save_path = [output_path filesep tmp{end-2} filesep 'disps' filesep tmp{end-1} filesep tmp{end}];
    end
    
    if not(isfolder(save_path))
        mkdir(save_path);
    end
    
    clear tmp;

    addpath(genpath(pwd));
    
    %% Adjust the resolution (if needded) to see if it will be a 3D or a 2D analysis
    nDimensions = length(res);
    if length(res)==3 && length(slice_range) == 1
        %The user only wants to analyze one slice, therefore, there is no Z
        %direction in the data and we can remove that from the variable res
        nDimensions = 2;
    end
    
    
    %% Define displacement measurement parameters
    param.path.output = save_path;
    param.path.installation = pwd;
    param.mask.flag = false;
    param.mask.cell = false;
    param.jacobMatrixFlag = false;
    param.maskMoving = [];
    param.maskRef = [];
    
    param.resolution.xy = res(1); % units in um
    if nDimensions==3
        param.resolution.z = res(3); % units in um
    else
        param.resolution.z = 1; % units in um
    end
    
    param.grid.minSpacing.xy = 30; % units in px (positive integer number )
    param.grid.minSpacing.z = 30; % units in px (only needed for 3D Analysis -- positive integer number)
    param.mask.beads = false; % true or false
    
    
    % Advanced parameters:
    param.multiscale.num = 3;
    
    param.multiscale.pyramidSchedule = [4 * ones(1,nDimensions); 2 * ones(1,nDimensions); ones(1,nDimensions)]; % For each scale; [x,y,z]
    param.grid.spacingSchedule = [4 * ones(1,nDimensions); 2 * ones(1,nDimensions); ones(1,nDimensions)]; % For each scale; [x,y,z]
    param.grid.passiveEdgeGridPointNum = zeros(1,nDimensions) ; % For each scale <-- An integer value in the range [0,4]. If not sure, use 0. A value of 4 will avoid all deformations at the edge of the image. Make sure that 2*passiveEdgeGridPointNum < ControlPointGridSize in each dimension
    param.metric.type = 'normXCorr'; % 'normXCorr' or 'mutualInfo' or 'meanSquares'
    param.metric.mutualInfo.numHistBins = [16 32 32]; % For each scale. Typically 16 or 32 are good values. Only valid if (shiftParam.pre.elastix.metric.type='mutualInfo')
    param.optim.method = 'adapStochGradDesc'; % 'qnLBFGS' or 'adapStochGradDesc'
    param.optim.asgd.speed = false; % Only valid if (dispParam.optim.method='adapStochGradDesc')
    param.optim.iterNum = [100 200 200];% For each scale.
    param.optim.evalSampleNum = [5000 5000 5000]; % For each scale. Empty [] --> full
    
    
    %% CODE
    
    %Change nDimensions back to the dimensions of the original data (even if I
    %only use one slice)
    nDimensions = length(res);     
    
    im_stack = read3Dim([files(fff).folder filesep files(fff).name]);
    timepoints = 1:size(im_stack,3);
    
    

    
    
    switch strategy
        case 'dir'
            %Check where the reference time point is within the list of
            %timepoints
            ref_indx = find(timepoints == ref_tp);
            
            if nDimensions == 2
                %Read the reference image
                refIm = im_stack(:,:,ref_indx);
            else
                
            end
            
            for ii = 1:length(timepoints)
                disp(['Time point ' num2str(timepoints(ii)) ' / ' num2str(timepoints(end)) '...']);
                
                if ii == timepoints(ref_indx)                    
                    disp('... This is the reference image so I set disps to 0');
                    
                    %I put zeros in the displacement field
                    dispField = [];
                    registeredIm = [];
                    jacobianMat = [];
                else
                    %Read the current image
                    if nDimensions == 2
                        im = im_stack(:,:,ii);
                    else
                        
                    end
                    
                    %REMOVE IF NEEDED!
                    im = imadjust(im);
                    refIm = imadjust(refIm);
                    
                    if not(isempty(slice_range))
                        [dispField,registeredIm,jacobianMat] = dispCalc(im(:,:,slice_range),refIm(:,:,slice_range),param);
                    else
                        [dispField,registeredIm,jacobianMat] = dispCalc(im,refIm,param);
                    end  
                end
                if not(flag_onlydisps)
                    save([save_path filesep 'tp_' num2str(ii) '.mat'],'dispField','registeredIm','jacobianMat','ref_tp','strategy','param');
                else
                    save([save_path filesep 'tp_' num2str(ii) '.mat'],'dispField','ref_tp','strategy','param');
                end
            end
        case 'seq'
            if not(isa(ref_tp,'double'))
                ref_tp = str2double(ref_tp);
            end
            for ii = 1:length(timepoints)
                
                if ii < (ref_tp + 1)
                    %I put zeros in the displacement field
                    dispField = [];
                    registeredIm = [];
                    jacobianMat = [];
                    
                else
                    if nDimensions == 2
                        %Read the reference image
                        refIm = im_stack(:,:,timepoints(ii-ref_tp));
                        
                        %Read the current image
                        im = im_stack(:,:,ii);
                    else
                        
                        
                    end
                    
                    %REMOVE IF NEEDED!
                    im = imadjust(im);
                    refIm = imadjust(refIm);
                    
                    if not(isempty(slice_range))
                        [dispField,registeredIm,jacobianMat] = dispCalc(im(:,:,slice_range),refIm(:,:,slice_range),param);
                    else
                        [dispField,registeredIm,jacobianMat] = dispCalc(im,refIm,param);
                    end
                    
                    
                end
                
                %Save
                if not(flag_onlydisps)
                    save([save_path filesep 'tp_' num2str(ii) '.mat'],'dispField','registeredIm','jacobianMat','ref_tp','strategy','param');
                else
                    save([save_path filesep 'tp_' num2str(ii) '.mat'],'dispField','ref_tp','strategy','param');
                end
            end
    end
    
end
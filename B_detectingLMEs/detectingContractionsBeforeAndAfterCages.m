%parameters: res=1.351, dist_fold=180

%Turn off the spitting figures option
set(0,'DefaultFigureVisible','off');

clear; close all; clc;
addpath('utilities');
addpath('getLargestCc');

%input_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\DaysInBMPFlashes_displ\DaysInBMPFlashes'; res = 1.135; dist_fold = 0; minimum_event_duration = 7; th = 0.4;
%input_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\Inhibitors\Exp20230523'; res = 1.41; dist_fold = 0; minimum_event_duration = 7; th = 0.4; %here dist_fold = 180 if only CNTL or dist_fold = 0 if with inhibition in excel file
%input_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\Inhibitors\Exp20230518'; res = 1.41; dist_fold = 0; minimum_event_duration = 7; th = 0.4; %here dist_fold = 180 if only CNTL or dist_fold = 0 if with inhibition in excel file
%input_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\Inhibitors\Exp20230514'; res = 1.41; dist_fold = 0; minimum_event_duration = 7; th = 0.4; %here dist_fold = 180 if only CNTL or dist_fold = 0 if with inhibition in excel file
%input_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\Inhibitors\2APBdata'; res = 1.41; dist_fold = 0; minimum_event_duration = 7; th = 0.4; %here dist_fold = 180 if only CNTL or dist_fold = 0 if with inhibition in excel file
%input_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\60minRecAnd10MinCNTLdispl';  res = 1.135; dist_fold = 0; minimum_event_duration = 7; th = 0.4;
%input_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\CytoskeletonInhibitionsDispl'; res = 1.135; dist_fold = 0; minimum_event_duration = 7; th = 0.4;
%input_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\Inhibitors';
%input_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\WTandNTdefects';
input_path = 'C:\Users\u0137751\Documents\PhD\Calculated_Displacements\CalciumCages\Exp20241113_gcampAndNTD\disps\Exp20241113_gcampWell_RecordAfterCages';
%input_images_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\DaysInBMPFlashes';
%input_images_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\Inhibitors\Exp20230523';
%input_images_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\Inhibitors\Exp20230518';
%input_images_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\Inhibitors\Exp20230514';
%input_images_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\Inhibitors\2APBdata';
%input_images_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\Cytoskeleton_inhibitions_tif';
input_images_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\CaCages\Exp20241113_gcampAndNTD\Exp20241113_gcampWell_RecordAfterCages'; 
%input_images_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\Cytoskeleton_inhibitions_tif';
%input_images_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\Inhibitors';
%input_images_path = 'C:\Users\u0137751\Documents\PhD\Input_Data\WTandNTdefects';
output_path = input_path;

%Read all the files displacement fields
input_files = dir([input_path filesep '**\tp_1.mat']);

%Define the spatial resolution
res = 1.135; %um
%res = 1.41; %um

%Define the distance in pixels between the end of the folding and the end
%of the length of the organoid 
%%dist_fold = 225;
%dist_fold = 180;
dist_fold = 0;

%Define the minimum duration to be considered an event (in time points, not seconds)
minimum_event_duration = 9;

%Define the minimum displacement magnitude intensity for a contraction to
%be considered as such
th = 0.425;

%Get all the folders
folder_names = unique({input_files.folder}');

%Containers for the displacements
containerD_angles = [];
containerD_orientations = [];
containerD_avgdispmags = [];
containerD_maxdispmags = [];
containerD_dist2centralaxis = [];
containerD_durations = [];

containerD_experiment_names = {};
containerD_series_names = {};
containerD_conditions = {};
containerD_types = {};
containerD_organoid_ids = [];
containerD_organoidarea = [];
containerD_lengthsorganoid = [];
containerD_normdistances = [];
containerD_thresholds = [];
containerD_coordsfirstcell = [];
containerD_coordscentroid = [];
containerD_coordsmaxdisp = [];
containerD_firstcelldisp = [];
containerD_associatedFlash = [];

%Containers for the flashes

containerF_experiment_names = {};
containerF_series_names = {};
containerF_conditions = {};
containerF_types = {};
containerF_organoid_ids = [];
containerF_peak_locations = [];
containerF_flash_area = [];
containerF_starting_location = [];
containerF_length_vector = [];
containerF_angle_vector = [];
containerF_dist2centralaxis = [];
containerF_orientation_flash = [];
containerF_maxspread_centroids = [];

for ffff = 1:length(folder_names)
    tic
    %for ffff = 58 %:length(folder_names)
    %Define the path where the data is stored
    %data_path = 'J:\SET-BME-MAtrix-ME0029\Experimental\Data\Jorge\data_lorenzo\Inhibitors\2APBdata\disps\exp2\series3_xyres1.41';
    %data_images_path = 'D:\data_lorenzo\Inhibitors\2APBdata';
    data_path = folder_names{ffff};
    tmp = strsplit(data_path,filesep);
    % data_images_path = [input_images_path filesep tmp{end-3}];
    data_images_path = input_images_path ;
    
    %Get metadata
    organoid_name = tmp{end};
    experiment_name = tmp{end-1};
    clear tmp;
    
    disp(['Analyzing file: ' experiment_name ' - ' organoid_name ' (' num2str(ffff) '/' num2str(length(folder_names)) ')...']);

    
    if isfile([data_images_path filesep 'NameChanges_LMforGraph.xlsx'])
        %Read the excel table with the guidelines
        tab_guide = readtable([data_images_path filesep 'NameChanges_LMforGraph.xlsx']);

        %Get the old names
        exp_names = tab_guide.NewName;

        %Get the indices in the table where the current experiment name is
        %present
        guidance = cell2mat(table2array(tab_guide(strcmp(experiment_name,exp_names),strcmp(organoid_name,tab_guide.Properties.VariableNames))));

        %Check the details
        tmp = strsplit(guidance,'-');
        flag_continue = true;
        flag_crop = false;
        flag_organoidtoanalyze = 'both';
        if strcmp(tmp{1},'yes')

            %I can analyze it
            if strcmp(tmp{2},'reverse')
                %We need to reverse this organoid
                flag_crop = true;
                rot_angle=180;
            elseif strcmp(tmp{2},'ok')
                flag_crop = true;
                rot_angle=0;
            elseif strcmp(tmp{2},'all')
                flag_crop = false;
                rot_angle=0;
            elseif strcmp(tmp{2},'rot90')
                flag_crop = false;
                rot_angle=90;
            end

            if not(strcmp(tmp{3},'both'))
                flag_organoidtoanalyze = tmp{3};
            end
        else
            %I don't have to analyze this one
            flag_continue = false;
        end
        condition = tmp{4};
        type = tmp{5};
    else   
        %We are processing a DEFECT data
        flag_continue = true;
        flag_crop = false;
        flag_organoidtoanalyze = 'both';
        rot_angle=0;

        if contains( experiment_name , 'WT' )
            condition = 'WT';
        else
            condition = 'NTD';
        end

        type = 'long';
    end
    
    if flag_continue
        
        %Read all the files displacement fields
        files = dir([data_path filesep '*.mat']);
        
        %Order them by number
        timepoints = zeros(1,length(files));
        for ii = 1:length(files)
            file_name = files(ii).name;
            tmp = strsplit(file_name,'_');
            timepoints(ii) = str2double(cell2mat(regexp(tmp{end},'\d*','Match')));
        end
        clear tmp;
        %Sort them in ascending order
        [timepoints,indices] = sort(timepoints);
        files = files(indices);
        
        
        %Define the files that are going to be analyzed (we remove the first ones
        %because of possible artifacts)
        st_tp = 9;
        file_range = st_tp:length(files);
        
        
        %Load the GCamp image
        disp('Loading the GCamp 3D image...');
        tmp = files(file_range(1)).folder;
        tmp = strsplit(tmp,filesep);
        im_gc = read3Dim([data_images_path filesep tmp{end} filesep 'tp1_ch1.tif']);

        field_size = [size(im_gc,1) size(im_gc,2) numel(file_range)];

        %Create the maximum projection
        im_gc_2D = max(im_gc,[],3);

        %Filter the image
        lightenDarkRegions.flag = false;
        [im_for_mask,~] = cellFilter(im_gc,lightenDarkRegions,0.15,10,99.99);
        clear im_gc;
        
        %Rotate the image so that all the organoids are aligned with the Y
        %axis.
        im_gc_2D = imrotate(im_gc_2D,rot_angle);
        im_for_mask = imrotate(im_for_mask,rot_angle);

        %Create a 3D mask
        disp('Processing the mask...');
        mask_organoid = imbinarize(im_gc_2D);
        mask_organoid = bwmorph3(mask_organoid,"clean");
        mask_organoid = imfill(mask_organoid,"holes");
        mask_organoid = bwareaopen(mask_organoid,500);
        mask_organoid = getLargestCc(mask_organoid,[],2);      
       

        %Create containers to store the displacements
        container_dispsX = zeros(field_size,'single');
        container_dispsY = zeros(field_size,'single');
        
        %Loop through all the files and stack all the displacements
        for ii = 1:length(file_range)
            
            disp(['Reading displacement ' num2str(file_range(ii)) ' / ' num2str(file_range(end)) '...']);
            
            %Read the displacements (7 step version)
            load([files(file_range(ii)).folder filesep files(file_range(ii)).name],'dispField');
            
         
            container_dispsX(:,:,ii) = imrotate(dispField.X,rot_angle);
            container_dispsY(:,:,ii) = imrotate(dispField.Y,rot_angle);

            if rot_angle==90
                container_dispsY(:,:,ii) = - container_dispsY(:,:,ii);
            elseif rot_angle==180
                container_dispsX(:,:,ii) = - container_dispsX(:,:,ii);
                container_dispsY(:,:,ii) = - container_dispsY(:,:,ii);
            end
        
            
            clear dispField;
        end
        
        mag_disps = sqrt(container_dispsX.^2 + container_dispsY.^2);  
        
        %%
        
        N = 10;
        S = 6;
        figure('units','normalized','outerposition',[0 0 1 1]);   
        subplot(1,2,1)
        hold on;
        set(gca, 'YDir','reverse');
        title('Average displacement vectors (red) for each detected event');
        
        %Get the number of organoids;
        cc = regionprops(mask_organoid,'PixelIdxList','Centroid',"PixelList","MajorAxisLength",'MinorAxisLength');
        
        if not(strcmp(flag_organoidtoanalyze,'both'))
            %I need to ignore one of the organoids
            
            % Get X-coordinates of centroids
            x_coords = [cc.Centroid];
            x_coords = x_coords(1:2:end); % Extract X-coordinates only
            
            % Determine which component is more to the left
            if x_coords(1) < x_coords(2)
                left_component_idx = 1;
                right_component_idx = 2;
            else
                left_component_idx = 2;
                right_component_idx = 1;
            end
            
            if strcmp(flag_organoidtoanalyze,'left')
                selected_organoids = left_component_idx;
            else
                selected_organoids = right_component_idx;
            end
        else
            selected_organoids = 1:length(cc);
            % if length(cc)>2
            %     selected_organoids = selected_organoids(1:end-1);
            % end
        end
        
        %Loop through the organoids present in the image
        for ii = selected_organoids
            disp(['Analyzing organoid ' num2str(ii) ' / ' num2str(length(selected_organoids)) '...']);

            %Get this organoid
            mask_this_organoid_2D = false(size(mask_organoid));
            mask_this_organoid_2D(cc(ii).PixelIdxList) = true;
            subplot(1,2,1)
            hold on;
            visboundaries(mask_this_organoid_2D,'color','k');daspect([1 1 1]);                      
       

            %Check the length of the organoid
            length_this_organoid = max(cc(ii).PixelList(:,2));
            
            [rows,columns] = ind2sub(size(mask_this_organoid_2D),find(mask_this_organoid_2D));
            sorted_matrix = sortrows([rows,columns], 1);
            % rows_unique = unique(rows);
            rows_unique = unique(sorted_matrix(:,1));
            middle_line = zeros(length(rows_unique),1);
            for kk =1:length(rows_unique)
                tmp = sorted_matrix(sorted_matrix(:,1)==rows_unique(kk),2);
                middle_line(kk) = (max(tmp) + min(tmp)) / 2;
            end
            
    
            %Remove everything that happens below the folding
            if flag_crop
                mask_this_organoid_2D(length_this_organoid-dist_fold+1:end,:) = false;
            end        

            %Get the 2D version of this organoid mask
            props = regionprops(mask_this_organoid_2D,'BoundingBox','MajorAxisLength','MinorAxisLength');
            bb = props.BoundingBox;

            %Get the central line of the organoid (you can uncomment these two lines if you want to check visually)
            scatter(middle_line,rows_unique,'.','MarkerEdgeColor',[0.8 0.8 0.8]);axis tight;

            % c_line =[middle_line,(1:length(rows_unique))'];
            c_line =[middle_line,rows_unique];
            
           %% PROCESSING FLASHES

            %3D Segment the timelapse
            mask_organoid_3D=repmat(mask_this_organoid_2D,1,1,size(im_for_mask,3));
            bw = im_for_mask > prctile(im_for_mask(mask_organoid_3D),99.5);
            bw = and(bw,mask_organoid_3D);        
            
            bw = bwmorph3(bw,"majority");
            SE = strel("sphere",1);
            bw = imdilate(bw,SE);
            %bw = logical(im2mat(bdilation(bw)));
            for zz = 1:size(bw,3)
                bw(:,:,zz) = imfill(bw(:,:,zz),"holes");
            end
            bw = imerode(bw,SE);
            %bw = logical(im2mat(berosion(bw)));
            bw = bwmorph3(bw,"clean");
            bw = and(bw,mask_organoid_3D);
            for zz = 1:size(bw,3)
                bw(:,:,zz) = bwareaopen(bw(:,:,zz),100);
            end
            %Get the connected components
            voxel_list = table2array(regionprops3(bw,'VoxelIdxList'));

            [~, ~, tmp3]= cellfun(@(x) ind2sub(size(bw),x),voxel_list,'UniformOutput',false);
            flash_starting_tp = cell2mat(cellfun(@(x) min(x),tmp3,'UniformOutput',false));

            

            flashcrop_list = table2array(regionprops3(bw,"Image"));
            props = table2array(regionprops3(bw,"VoxelIdxList"));

            %Get the number of flashes
            nFlashes = length(voxel_list);
            disp([num2str(nFlashes) ' flashes were found!']);
            %Get the location of the maximum intensity within this flash
            peak_locations = zeros(nFlashes,3);
         
            for zz = 1:nFlashes
                [~,pos] = max(im_for_mask(voxel_list{zz}));
                [row,col,slice] = ind2sub(size(im_for_mask),voxel_list{zz}(pos));
                coords_peakcell = [row,col];
                peak_locations(zz,:) = [row,col,slice];

                %Save metadata
                containerF_experiment_names = [containerF_experiment_names;experiment_name];
                containerF_series_names = [containerF_series_names;organoid_name];
                containerF_organoid_ids = [containerF_organoid_ids;ii];
                containerF_conditions = [containerF_conditions;condition];
                containerF_types = [containerF_types;type];

                containerF_peak_locations = [containerF_peak_locations;row,col,slice];               

               
                %Get an image with only the flash as true
                flash = false(size(bw));
                flash(props{zz}) = true;

                %Get the centroid of the flash at the slice at which it
                %starts
                coords_firstcell = regionprops(flash(:,:,flash_starting_tp(zz)),'Centroid');
                coords_firstcell = coords_firstcell.Centroid;
                coords_firstcell = [coords_firstcell(2) coords_firstcell(1)];
                containerF_starting_location = [containerF_starting_location; coords_firstcell flash_starting_tp(zz)];

                %Calculate the area of the flash
                [area_flash,pos] = max(squeeze(sum(sum(flash))));            
                %Save the maximum area in microns
                containerF_flash_area = [containerF_flash_area;area_flash * res^2];    

                %Get the centroid at this slice
                centroid_flash = regionprops(flash(:,:,pos),'Centroid');
                centroid_flash = centroid_flash.Centroid;
                %Express it as [row, column]
                centroid_flash = [centroid_flash(2) centroid_flash(1)];
                containerF_maxspread_centroids = [containerF_maxspread_centroids;centroid_flash,pos];

                %Calculate the vector that connects the first pixel that
                %gets illuminatede with the centroid of the maxmimum spread
                vector = centroid_flash - coords_firstcell;
                %Save the length of the vector
                containerF_length_vector = [containerF_length_vector;sqrt(vector(1)^2+vector(2)^2)];
                %Save the angle of this vector with the Y axis
                containerF_angle_vector = [containerF_angle_vector; rad2deg(atan2(vector(1), vector(2)))];

                %Calculate the distance to the central axis               
                d = pdist2([coords_firstcell(2),coords_firstcell(1)],c_line,'euclidean');
                d = sort(d);
                containerF_dist2centralaxis = [containerF_dist2centralaxis;d(1)*res];

                %Check if the first cell that flashes is to the right or left of the central line
                if coords_firstcell(2) <= c_line(c_line(:,2)==floor(coords_firstcell(1)),1)
                    %The coordinated event happens to the left of the central line
                    orientation_this_organoid = 0;
                else
                    %The coordinated event happens to the right of the central line
                    orientation_this_organoid = 1;
                end
                containerF_orientation_flash = [containerF_orientation_flash;orientation_this_organoid];

            end





            %%
            

         

            %Get the magnitude of the displacement field and process it a bit             
            mag_disps_processed = mag_disps;
            mag_disps_processed(not(repmat(mask_this_organoid_2D,1,1,size(mag_disps,3)))) = 0;    

            %th = 4*median(mag_disps_processed(mask_this_organoid_2D));
            mag_bin = mag_disps_processed>th;
            
            subplot(1,2,2)
            tmp = mag_disps;
            tmp(not(repmat(mask_organoid,1,1,size(mag_disps,3)))) = 0;
            imshow(max(tmp,[],3),[]);
            colormap(jet(256));colorbar; caxis([0 1.5]);
%             mag_disps_processed = mag_disps_processed - mean(mag_disps_processed,3);
%             mag_disps_processed(mag_disps_processed<0) = 0;
%             mag_disps_processed = mat2gray(mag_disps_processed);
%             mag_bin = (mag_disps_processed>0.2) & (mag_disps_processed<10);
%             mag_bin = mag_disps_processed > (mean(mag_disps_processed(:)) + 10 * std(mag_disps_processed(:)));
            clear mag_disps_processed;
            
            %Get the segmented contractions and keep only the ones that last longer than 6 tps
            props = regionprops3(mag_bin,'BoundingBox','VoxelIdxList','Centroid');            
            n_detected_events = 0;            
            if not(isempty(props))
                durations = props.BoundingBox(:,end);
                indx = find(durations>=minimum_event_duration);
                
                for jj = 1:size(props,1)
                    if not(ismember(jj,indx))
                        mag_bin(props.VoxelIdxList{jj}) = false;
                    end
                end
               
                n_detected_events = length(indx);                
            end
            
            %Loop through the detected coordinated events
            contraction_containerX = zeros(field_size(1:2));
            contraction_containerY = zeros(field_size(1:2));
                
               
            disp(['Extracting features from ' num2str(n_detected_events) ' events ...']);
            
            
            for jj = 1:n_detected_events
                %Create a mask for all the detected coordinated events
                mag_bin = false(size(mag_bin));
                
                %Set to true the voxels of this event
                mag_bin(props.VoxelIdxList{indx(jj)}) = true;
                
                mag_event = sqrt(container_dispsX(props.VoxelIdxList{indx(jj)}).^2+container_dispsY(props.VoxelIdxList{indx(jj)}).^2);
                
                
                %Detect where the first cell is
                [rows,cols,ts] = ind2sub(size(mag_bin),props.VoxelIdxList{indx(jj)});
                [~,pos] = min(ts);
                coords_firstcell = [rows(pos),cols(pos),ts(pos)];
                %We modify the tp at which it happens so that it is aligned
                %with the gcamp data
                containerD_coordsfirstcell = [containerD_coordsfirstcell;rows(pos),cols(pos),ts(pos)+st_tp-1];
                
                %Detect the first cell's displacement                
                containerD_firstcelldisp = [containerD_firstcelldisp;mag_disps(rows(pos),cols(pos))];
                
                                
                %Detect where the maximum displacement is
                tmp = mag_disps;
                tmp(not(mag_bin)) = 0;
                [~,pos] = max(tmp,[],'all','linear');                
                [row,col,t] = ind2sub(size(tmp),pos);
                
                %We modify the tp at which it happens so that it is aligned
                %with the gcamp data
                containerD_coordsmaxdisp = [containerD_coordsmaxdisp;row,col,t+st_tp-1];
                
                containerD_maxdispmags = [containerD_maxdispmags;max(mag_event(:))];
                containerD_avgdispmags = [containerD_avgdispmags;mean(mag_event(:))];
                
                containerD_organoidarea = [containerD_organoidarea;sum(mask_this_organoid_2D(:)) * res^2];
                
                %Get the boundary box of this coordinated event
                bb = props.BoundingBox(indx(jj),:);
                
                %Sum project their displacements X
                px = sum(container_dispsX(ceil(bb(2)):ceil(bb(2))+bb(5)-1,...
                    ceil(bb(1)):ceil(bb(1))+bb(4)-1,...
                    ceil(bb(3)):ceil(bb(3))+bb(6)-1),3);
                
                contraction_containerX(ceil(bb(2)):ceil(bb(2))+bb(5)-1,...
                    ceil(bb(1)):ceil(bb(1))+bb(4)-1) = px;
                
                %Sum project their displacements Y
                py = sum(container_dispsY(ceil(bb(2)):ceil(bb(2))+bb(5)-1,...
                    ceil(bb(1)):ceil(bb(1))+bb(4)-1,...
                    ceil(bb(3)):ceil(bb(3))+bb(6)-1),3);
                
                contraction_containerY(ceil(bb(2)):ceil(bb(2))+bb(5)-1,...
                    ceil(bb(1)):ceil(bb(1))+bb(4)-1) = py;
                
                %Calculate the mean vector
                mean_vector = [mean(px(:)) mean(py(:))];
                
                %Get the centroid
                centroid = props.Centroid(indx(jj),[1,2]);     
                tmp = props.Centroid(indx(jj),[2,1,3]);
                tmp(3) = round(tmp(3)) + st_tp-1;
                containerD_coordscentroid = [containerD_coordscentroid; tmp];
               
                 % container_coordscentroid = [container_coordscentroid; props.Centroid(indx(jj),[2,1,3]) + [0 0 st_tp-1]];
                % Calculate the angle between the mean_vector and the Y-axis
                angle_rad = atan2(mean_vector(1), mean_vector(2));
                
                %Save the angle with respect to the Y axis
                containerD_angles = [containerD_angles;rad2deg(angle_rad)];
                
                %Check if centroid is to the right or left of the central line
                % if centroid(1) <= c_line(c_line(:,2)==floor(centroid(2)),1)
                if coords_firstcell(2) <= c_line(c_line(:,2)==floor(coords_firstcell(1)),1)
                    %The coordinated event happens to the left of the central line
                    orientation_this_organoid = 0;
                else
                    %The coordinated event happens to the right of the central line
                    orientation_this_organoid = 1;
                end
                
                % Save the part of the organoid in which the event happens (0
                % is left, 1 is right)
                containerD_orientations = [containerD_orientations;orientation_this_organoid];
                
                
            
                %Save the distance between the event and the central axis                
                d = pdist2([coords_firstcell(2),coords_firstcell(1)],c_line,'euclidean');
                d = sort(d);
                containerD_dist2centralaxis = [containerD_dist2centralaxis;d(1)*res];
                
                
                %Save the diration of the event
                containerD_durations = [containerD_durations;durations(indx(jj))];
                
                               
                %Save metadata
          
                containerD_experiment_names = [containerD_experiment_names;experiment_name];
                containerD_series_names = [containerD_series_names;organoid_name];
                containerD_organoid_ids = [containerD_organoid_ids;ii];
                containerD_conditions = [containerD_conditions;condition];
                containerD_types = [containerD_types;type];
                containerD_lengthsorganoid = [containerD_lengthsorganoid; cc(ii).MajorAxisLength*res, cc(ii).MinorAxisLength*res];
                containerD_normdistances = [containerD_normdistances; d(1)/cc(ii).MinorAxisLength, centroid(2)/cc(ii).MajorAxisLength];
                containerD_thresholds = [containerD_thresholds;th];

                
                subplot(1,2,1);
                hold on;
                %Plot the displacements
                quiver(ceil(bb(1)):N:(ceil(bb(1))+bb(4)-1),...
                    ceil(bb(2)):N:(ceil(bb(2))+bb(5)-1),...
                    px(1:N:end,1:N:end),py(1:N:end,1:N:end),3,'color',"#7E2F8E");
                
                %         %Plot the mean vector
                quiver(centroid(1),centroid(2),mean_vector(1),mean_vector(2),'AutoScaleFactor',20,'MaxHeadSize',20,'color',"r",'LineWidth',3);
                
                %         figure
                %         quiver(px,py,0.4,'color',"#7E2F8E");
                %         hold on;
                %         quiver(mean_vector(1),mean_vector(2),1,'color','k')
                %         scatter(centroid(2),centroid(1),'ro')
                
            end
            
            %     quiver(1:N:field_size(2),1:N:field_size(1),contraction_container.X(1:N:end,1:N:end),contraction_container.Y(1:N:end,1:N:end),S,'color',"#7E2F8E");
            %     daspect([1 1 1]);
            %     axis tight;
            
            clear props;
            

            %For every contraction, find its closest flash (%finds the
            %nearest neighbor in X for each query point in Y )
            X = containerF_starting_location(strcmp(containerF_series_names,organoid_name) & ...
                strcmp(containerF_experiment_names,experiment_name) & ...
                containerF_organoid_ids == ii,:);
            Y = containerD_coordsfirstcell(strcmp(containerD_series_names,organoid_name) & ...
                strcmp(containerD_experiment_names,experiment_name) & ...
                containerD_organoid_ids == ii,:);

            if not(isempty(X)) && not(isempty(Y)) %%% Lore added && not(isempty(Y)) to avoid error in the case of detected some flashes but 0 movements detected
                Idx = knnsearch(X,Y);

                %This gives me the index within the flases of this organoid,
                %but I want the overall index of the full table
                [~, index]=ismember(X(Idx,:),containerF_starting_location,'rows');

                %I add +1 because Excel adds 1 row on top for the titles.
                containerD_associatedFlash = [containerD_associatedFlash;index+1];
            else
                containerD_associatedFlash = [containerD_associatedFlash;nan(size(Y,1),1)];
            end
            

            
        end
        
        %Get the indices of this specific image
        tmp = find(strcmp(containerD_experiment_names,experiment_name) & strcmp(containerD_series_names,organoid_name));
        angles = containerD_angles(tmp);        
        angles_R = angles(containerD_orientations(tmp)==1);
        angles_L = angles(containerD_orientations(tmp)==0);
        
        %Define the saving path
        tmp = strsplit(data_path,filesep);
        save_path = [output_path filesep tmp{end-3} filesep 'eventAnalysis'];
        if not(isfolder(save_path))
            mkdir(save_path);
        end
        
        %Save the figure with the organoid and the detected events
        saveas(gcf,[save_path filesep experiment_name '-' organoid_name '-events.png']);      
        
        %Create and save the figure with the angles
        figure
        subplot(1,2,1)
        h_p = polarhistogram(deg2rad(angles_L),20);
        set(gca,'ThetaZeroLocation','bottom');
        title('Displacement orientations at left side');
        subplot(1,2,2)
        polarhistogram(deg2rad(angles_R),20);
        set(gca,'ThetaZeroLocation','bottom');
        title('Displacement orientations at right side');
        saveas(gcf,[save_path filesep experiment_name '-' organoid_name '-angles.png']);    
          
        close all;

        


        %Create a table with all the data
        T1 = table(...
            containerD_experiment_names,containerD_series_names,...
            containerD_organoid_ids,containerD_organoidarea,containerD_lengthsorganoid,...
            containerD_durations,containerD_dist2centralaxis,containerD_maxdispmags,...
            containerD_avgdispmags,containerD_firstcelldisp,containerD_orientations,...
            containerD_angles,containerD_coordsfirstcell,containerD_coordscentroid,...
            containerD_coordsmaxdisp,containerD_normdistances,containerD_thresholds,...
            containerD_conditions,containerD_types,containerD_associatedFlash);

        T2 = table(containerF_experiment_names,containerF_series_names,...
            containerF_conditions, containerF_types, containerF_organoid_ids,...
            containerF_peak_locations,containerF_flash_area,containerF_starting_location,...
            containerF_length_vector,containerF_angle_vector,containerF_dist2centralaxis,...
            containerF_orientation_flash,containerF_maxspread_centroids);



        writetable(T1,[output_path filesep 'eventAnalysis.xlsx'],'Sheet','contractions');
        writetable(T2,[output_path filesep 'eventAnalysis.xlsx'],'Sheet','flashes');
        save([output_path filesep 'eventAnalysis.mat'],'T1','T2');
        

        clear T1 T2;
    else
        disp('This image does not need analysis');
    end
    
     disp(['Completed file: ' experiment_name ' - ' organoid_name ' (' num2str(ffff) '/' num2str(length(folder_names)) ') in ' num2str(toc/60) ' mins']);
end




figure;
plot3(containerF_maxspread_centroids(:,1),containerF_maxspread_centroids(:,2),containerF_maxspread_centroids(:,3),'rx')
hold on;
plot3(containerD_coordsfirstcell(:,1),containerD_coordsfirstcell(:,2),containerD_coordsfirstcell(:,3),'o')
hold on;
plot3(containerD_coordsmaxdisp(:,1),containerD_coordsmaxdisp(:,2),containerD_coordsmaxdisp(:,3),'bo')
daspect([1 1 1]);
xlabel('X'); ylabel('Y'); zlabel('T')';
% %Get the indices of this specific image
% tmp = find(strcmp(container_date_names,date_name) & strcmp(container_experiment_names,experiment_name) & strcmp(container_series_names,series_name));
% 
% 
% angles_R = container_angles(container_orientations(tmp)==1);
% angles_L = container_angles(container_orientations(tmp)==0);
% 
% 
% subplot(1,3,2)
% h_p = polarhistogram(deg2rad(angles_L),20);
% set(gca,'ThetaZeroLocation','bottom');
% title('Displacement orientations at left side');
% subplot(1,3,3)
% polarhistogram(deg2rad(angles_R),10);
% set(gca,'ThetaZeroLocation','bottom');
% title('Displacement orientations at right side');


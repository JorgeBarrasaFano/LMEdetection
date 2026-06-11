%    This file is part of cellMat.
%     Copyright (C) 2016 Bme, Dep. Mech. Engineering, KUleuven (Belgium)
%     Copyright (C) 2016 Alvaro Jorge-Penas
%
%     This library is free software: you can redistribute it and/or modify
%     it under the terms of the GNU Lesser General Public License as published
%     by the Free Software Foundation, either version 3 of the License, or
%     (at your option) any later version.
%
%     This software is provided "as is",
%     but WITHOUT ANY WARRANTY; without even the implied warranty of
%     MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
%     GNU Lesser General Public License for more details
%     <http://www.gnu.org/licenses/>.

function [dispField,registeredIm,jacobianMat] = dispCalc(im,refIm,param)


%%  Build required folders for calculations 

% Main folder
calcFolder = [param.path.output filesep 'elastixDispCalc'];
if ~exist(calcFolder,'dir')
    mkdir(calcFolder)
end
% Folder for the images
imFolder = [calcFolder filesep 'images'];
if ~exist(imFolder,'dir')
    mkdir(imFolder)
end
% Folder for the parameters
paramFolder = [calcFolder filesep 'parameters'];
if ~exist(paramFolder,'dir')
    mkdir(paramFolder)
end
% Folder for the results
resFolder = [calcFolder filesep 'elastixOutput'];
if exist(resFolder,'dir')
    rmdir(resFolder,'s')
end
mkdir(resFolder)


%% Parameter file 

% Parse the input/default options for the Parameter File
param.imDim = length(size(squeeze(im)));
param.mask.flag = or(param.mask.beads,param.mask.cell);
param.outImType = 'nii'; 
[replaceStrIn,replaceStrOut,deleteLineKeyword] = parseElastixDispCalcParam(param);
% Copy and Modify the parameter file with the selected options
inFile = [param.path.installation filesep 'templates' filesep 'elastixDispCalcParam_template.txt'];
outFile = [paramFolder filesep 'elastixDispCalcParam.txt'];
deleteTextLines(deleteLineKeyword,inFile,outFile);
replaceMultiString(replaceStrIn,replaceStrOut,outFile,outFile);

%% Running (command line) file 

fixedImFileName = 'fixedIm';
movingImFileName = 'movingIm';
if param.mask.flag
    fixedMaskName = 'fixedMask';
    movingMaskName = 'movingMask';
end
imFormat = 'tiff'; % default format

% Copy and Modify the running (command line) file accordingly
elastixLibPath = [param.path.installation filesep 'external' filesep 'elastixLib'];
if param.jacobMatrixFlag
    inFile = [param.path.installation filesep 'templates' filesep 'elastixDispCalcRun_withJacobian_template.bat'];
else
    inFile = [param.path.installation filesep 'templates' filesep 'elastixDispCalcRun_template.bat'];
end

outFile = [calcFolder filesep 'elastixDispCalcRun.bat'];
runFile = outFile;
count = 1; countRmv =1; rmvLine{countRmv} = [];
strIn{count} = 'elastixLibPath'; strOut{count} = elastixLibPath; count=count+1;
strIn{count} = 'imReadPath'; strOut{count} = imFolder; count=count+1;
strIn{count} = 'parametersReadPath'; strOut{count} = paramFolder; count=count+1;
strIn{count} = 'fixedImName'; strOut{count} = [fixedImFileName '.' imFormat];  count=count+1;
strIn{count} = 'movingImName'; strOut{count} = [movingImFileName '.' imFormat]; count=count+1;
strIn{count} = 'parameterFileName'; strOut{count} = 'elastixDispCalcParam.txt'; count=count+1;
strIn{count} = 'savePath'; strOut{count} = resFolder; count=count+1;
if param.mask.flag
    strIn{count} = 'fixedMaskName'; strOut{count} = [fixedMaskName '.' imFormat]; count=count+1;
    strIn{count} = 'movingMaskName'; strOut{count} = [movingMaskName '.' imFormat]; count=count+1;
else
    rmvLine{countRmv} = 'SET fixedMask=%imPath%\fixedMaskName'; countRmv = countRmv+1;
    rmvLine{countRmv} = 'SET movingMask=%imPath%\movingMaskName'; countRmv = countRmv+1;
    rmvLine{countRmv} = 'ECHO Fixed Mask: %fixedMask%'; countRmv = countRmv+1;
    rmvLine{countRmv} = 'ECHO Moving Mask: %movingMask%'; countRmv = countRmv+1;
    strIn{count} = '-fMask %fixedMask% -mMask %movingMask%'; strOut{count} = '';  count=count+1;
end

rmvLine{countRmv} = 'SET iniTransfPath=iniTransfReadPath'; countRmv = countRmv+1;
rmvLine{countRmv} = 'SET iniTransf=%iniTransfPath%\iniTransfFileName'; countRmv = countRmv+1;
strIn{count} = '-t0 %iniTransf%'; strOut{count} = ''; count=count+1;

deleteTextLines(rmvLine,inFile,outFile);
replaceMultiString(strIn,strOut,outFile,runFile);

clear rmvLine strIn strOut inFile outFile count countRmv


%% Write images to disk

% Write the moving image to a file
if exist([imFolder filesep movingImFileName '.' imFormat ],'file')
    delete([imFolder filesep movingImFileName '.' imFormat ])
end
writeIm2File(im,imFolder,movingImFileName,imFormat);
% Write the fixed image to a file
if exist([imFolder filesep fixedImFileName '.' imFormat ],'file')
    delete([imFolder filesep fixedImFileName '.' imFormat ])
end
writeIm2File(refIm,imFolder,fixedImFileName,imFormat);

% Calculate the masks and write it to a file (if required)
if param.mask.beads
    % moving mask
    mask = uint8(1*bdilation(threshold(im),2));
    if exist([imFolder filesep movingMaskName  '.' imFormat],'file')
        delete([imFolder filesep movingMaskName  '.' imFormat])
    end
    writeIm2File(mask,imFolder,movingMaskName,imFormat);
    clear mask
    % fixed mask
    mask = uint8(1*bdilation(threshold(refIm),2));
    if exist([imFolder filesep fixedMaskName  '.' imFormat],'file')
        delete([imFolder filesep fixedMaskName  '.' imFormat])
    end
    writeIm2File(mask,imFolder,fixedMaskName,imFormat);
    clear mask
end
if and(isfield(param.mask,'cell'),param.mask.cell)
    % moving mask
     if exist([imFolder filesep movingMaskName  '.' imFormat],'file')
        delete([imFolder filesep movingMaskName  '.' imFormat])
    end
    writeIm2File(param.maskMoving,imFolder,movingMaskName,imFormat);
    clear mask
    % fixed mask
     if exist([imFolder filesep fixedMaskName  '.' imFormat],'file')
        delete([imFolder filesep fixedMaskName  '.' imFormat])
    end
    writeIm2File(param.maskRef,imFolder,fixedMaskName,imFormat);
    clear mask
end



%% Calculate the displacements 

[dispField,registeredIm,jacobianMat] = ffdImReg(runFile,resFolder,param);



%% Delete the temporal folder containing the images
try
    rmdir(imFolder,'s')
catch
    disp('Impossible to delete the temporal folder used by elastix to store the images under analysis')
end



disp('ok')

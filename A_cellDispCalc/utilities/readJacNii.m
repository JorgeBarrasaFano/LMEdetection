%    This file is part of TFMLAB.
%     Copyright (C) 2019-2020 Bme, Dep. Mech. Engineering, KUleuven (Belgium)
%     Copyright (C) 2019-2020 Jorge Barrasa-Fano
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

function jacobMat = readJacNii(fileName1,scale,resolution)


%% Read nii data 

niiData = load_nii(fileName1);
data = squeeze(niiData.img); clear niiData;

dim = length(size(data));

% Rotate approprietely the XY-plane 
data = rot90(data,-1);

jacobMat = flip(data,1);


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

function [experiment_name,store_path,result_folder_name] = getInfoFromSelectedFolder(folder)
%Get the experiment name and the store path
folder = strsplit(folder,filesep);
experiment_name = folder{end-1};
store_path = strjoin(folder(1:end-2),filesep);
result_folder_name = folder{end};
function overContrast = fileOverContrast(file)
% function overContrast = overContrast(file)
% Returns a boolean for whether overContrast was used in a file

try
    overContrast = file.overContrast;
catch
    overContrast = false;
end
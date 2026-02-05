function values = contrastValues(conts, factor, overContrast)
%
% Return a vector with a complete set of contrast values, ordered by index

values = [];
for c = 1:conts
    values = [values contrastFromIndex(c, conts, factor, overContrast)];
end

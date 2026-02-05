function [integral, nProp, sProp] = rocValue(noise, stim)

values = sort(unique([noise stim]), 'descend');
sCount = length(stim);
nCount = length(noise);
integral = 0;
nProp = zeros(1, length(values) + 1);
sProp = zeros(1, length(values) + 1);

for (index = 2:length(values) + 1)
    criterion = values(index - 1);
    nProp(index) = length(find(noise >= criterion)) / nCount;
    sProp(index) = length(find(stim >= criterion)) / sCount;
    integral = integral + (nProp(index) - nProp(index - 1)) * (sProp(index) + sProp(index - 1)) / 2.0;
end
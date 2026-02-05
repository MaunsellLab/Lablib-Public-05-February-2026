function label = contrastLabelFromIndex(index, contrasts, contrastFactor, overContrast)

value = contrastFromIndex(index, contrasts, contrastFactor, overContrast);
if (value == 200)
    label = sprintf('Over');
elseif (value < 10)  
    label = sprintf('%.1f%%', value);
else
    label = sprintf('%.0f%%', value);
end
function divider = pathDivider()
% Return a character for the path divider

vers = version;
if (vers(1) >= '6')
    divider = '/';
else
    divider = ':';
end

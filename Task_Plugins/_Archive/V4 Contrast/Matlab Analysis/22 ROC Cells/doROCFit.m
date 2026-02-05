function x = doROCFit(file, rocValues);

global obsX;
global obsY;

obsY = rocValues;
try
    file.overContrast;
catch
    file.overContrast = false;
end
if (file.overContrast)
    conts = length(rocValues) + 1;
else
    conts = length(rocValues);
end
for c = 1:conts
    obsX(c) = contrastFromIndex(c, conts, file.contrastFactor, file.overContrast);
end 
obsX = obsX(1:length(obsY));

% start with alpha at the contrast closed to ROC of 0.75

[y, i] = min(abs(rocValues - 0.75));
c = contrastFromIndex(i, length(rocValues), file.contrastFactor, false);

vlb = [0.1 0.1];                % lower bounds
vub = [1000 25];                % upper bounds
x0 = [c 2];                     % initial conditions

opts = optimset('fmincon');
opts = optimset(opts, 'LargeScale', 'off', 'Display', 'off');
opts = optimset(opts, 'MaxFunEvals', 1000);
[x, fval, flag, output] = fmincon('quickFunction', x0, ...
                    [], [], [], [], vlb, vub, [], opts);

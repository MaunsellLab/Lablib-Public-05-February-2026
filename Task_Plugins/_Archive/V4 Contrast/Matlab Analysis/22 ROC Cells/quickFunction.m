function fmin = quickFunction(A)

global obsX;
global obsY;

% Handling of optional problem-dependent parameters
if nargin > 1
%
if nargin > 2
%
 end
end
fmin = 0;
for c = 1:length(obsY)          % for each contrast
    y = 1.0 - 0.5 * exp(-(obsX(c) / A(1))^A(2));
    fmin = fmin + ((obsY(c) - y))^2;
end
if nargout > 1
    % Need to compute the contraint
    if nargout > 2
    % Need to compute the Hessian in this case
    end
end
return


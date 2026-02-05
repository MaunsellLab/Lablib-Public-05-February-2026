function fmin = contrastFunction(A)

global obsX;
global obsY;
global obsYSD;

% Handling of optional problem-dependent parameters
if nargin > 1
%
 if nargin > 2
%
 end
end
fmin = 0;
for index = 1:length(obsY)
    cn = obsX(index)^A(3);
    y = A(1) + A(2) * cn / (cn + A(4)^A(3));
    if (obsYSD(index) > 0)
        fmin = fmin + ((obsY(index) - y) / obsYSD(index))^2;
    else
        fmin = fmin + (obsY(index) - y)^2;
    end
end
if nargout > 1
    % Need to compute the contraint
    if nargout > 2
        % Need to compute the Hessian in this case
    end
end
return


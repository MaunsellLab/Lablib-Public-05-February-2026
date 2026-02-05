function fmin = activityGain(A)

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
for a = 1:2
	for c = 1:length(obsY)
        y = responseAGain(obsX(c), a, A);
        if (obsYSD(a, c) > 0)
            fmin = fmin + ((obsY(a, c) - y) / obsYSD(a, c))^2;
        else
            fmin = fmin + (obsY(a, c) - y)^2;
        end
    end
end

if nargout > 1
    % Need to compute the contraint
    if nargout > 2
        % Need to compute the Hessian in this case
    end
end
return


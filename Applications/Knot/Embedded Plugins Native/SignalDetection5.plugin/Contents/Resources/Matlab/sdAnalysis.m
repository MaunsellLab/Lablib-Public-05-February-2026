function [dprime, crit] = sdAnalysis(nHit, nMiss, nCR, nFA)
         %[dprime, ciDprime, crit, ciCrit] = sdAnalysis(nHit, nMiss, nCR, nFA)

%prob
if nHit ~=0
   pHit = nHit/(nHit + nMiss);
   if pHit == 1
      pHit = 0.99;
   end
elseif nHit ==0 
   pHit = 0.01;
end

if nFA ~=0
   pFA = nFA/(nFA + nCR);
   if pFA == 1
      pFA = 0.99;
   end
elseif nFA ==0 
   pFA = 0.01;
end

nNonmatch = nHit+nMiss;
nMatch = nFA+nCR;
%dprime
if nNonmatch>=1 & nMatch>=1
   dprime = norminv(pHit) - norminv(pFA);
   crit = (-0.5)*(norminv(pHit) + norminv(pFA));
else
   dprime =NaN; 
   crit =NaN;
end

% nBoot =1000;
% if nNonmatch >0 & nMatch >0
%    bootPHit = binornd(nNonmatch,pHit, [nBoot,1])/nNonmatch;
%    bootPFA = binornd(nMatch,pHit, [nBoot,1])/nMatch;
%    for iBoot =1:nBoot
%        bootDprime(iBoot) = norminv(bootPHit(iBoot)) - norminv(bootPFA(iBoot));
%        bootCrit(iBoot) = (-0.5)*(norminv(bootPHit(iBoot)) + norminv(bootPFA(iBoot)));
%    end
%    ciDprime = (prctile(bootDprime,97.5) - prctile(bootDprime,2.5));
%    ciCrit = (prctile(bootCrit,97.5) - prctile(bootCrit,2.5));
% else
%    ciDprime = NaN;
%    ciCrit = NaN;
% end



end


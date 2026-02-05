function pO = popOriForFileOri(fIndex, fOris, fBestOriIndex, pOris);
%
% Returns the correct index for mapping a file orientation index into a 
% population orientation index.   Population orientation indices count
% from the best orientation

pO = mod(fIndex - fBestOriIndex, fOris);
pO = pO * pOris / fOris + 1;

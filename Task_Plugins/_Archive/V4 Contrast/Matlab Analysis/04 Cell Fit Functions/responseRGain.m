function response = responseRGain(c, state, coef)

cn = c^coef(3);
if (state == 1)
    response = coef(1) + (coef(2) * cn / (cn + coef(4)^coef(3))) * coef(5);
else
    response = coef(1) + coef(2) * cn / (cn + coef(4)^coef(3));
end
return


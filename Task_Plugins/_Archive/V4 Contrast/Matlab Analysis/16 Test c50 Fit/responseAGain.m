function response = responseAGain(c, state, coef)

cn = c^coef(3);
if (state == 1)
    gain = coef(5);
else
    gain = 1;
end
response = (coef(1) + coef(2) * cn / (cn + coef(4)^coef(3))) * gain;
return


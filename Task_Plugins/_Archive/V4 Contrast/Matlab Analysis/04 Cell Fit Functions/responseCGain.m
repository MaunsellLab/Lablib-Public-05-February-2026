function response = responseCGain(c, state, coef)

if (state == 1)
    cn = (c * coef(5))^coef(3);
else
    cn = c^coef(3);
end
response = coef(1) + coef(2) * cn / (cn + coef(4)^coef(3));
return


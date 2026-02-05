function plotLinearFit(x, y, lineType)

[p, s] = polyfit(x, y, 1);
x1 = min(x);
x2 = max(x);
y1 = p(2) + p(1) * x1;
y2 = p(2) + p(1) * x2;
plot([x1 x2], [y1 y2], lineType);

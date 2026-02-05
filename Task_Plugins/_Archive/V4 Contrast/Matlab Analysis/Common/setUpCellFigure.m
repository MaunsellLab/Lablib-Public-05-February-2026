function setUpCellFigure(f, file, n);

figure(f);
clf;
set(f, 'PaperPosition', [0.25 0.25 8.0 10.50], 'PaperOrientation', 'portrait');
writeCellHeader(file, n);

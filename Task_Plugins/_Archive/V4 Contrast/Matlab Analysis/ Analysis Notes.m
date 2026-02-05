In the listings, the order of the fit parameters is m, Rmax, n, c50

Basic analysis

    ConvertToMatlab
    01 Convert Text files to convert the .m files to .mat files
    03 Cell summary files to make Summary.mat (fileSummary) which has a description of
            what is in each file, and meanRates, and eotCode counts.  
    04 Cell Fit Functions -- uses fileSummary to make fitSummary, which has the 
            parameters from fitting every function

For the manuscript:

    Used 04 Cell Fit Functions to make the fit summaries for valid files.  I set the criterion to 20 repeats for 5
        orientations (100) or 12 repeats for 12.  This yields
        134 files, 80 from Porthos and 51 from Athos
        
    Used 04 Cell Fit Functions to make a figure of an example cell (wafac01) contrast response function (file 108)
         04 Cell Fit Functions to make a figure of examples of functions fit to a cell (waaob00)
         
    Used responseParameters to make plot of c50, Rmax and n distributions for the attended condition.
    
    Used 06 Population plots to make the average tuning curves for all, attention modulated (25% n= 39), 
        and low C50 (20% modulated, <15%, n = 19).
        
    Used 20 Parameter Change Hist to show how attention changed the values of c50, rmax, etc. 
    
    Used overcontrast to make scatter plots of response and attentional modulation by overcontrast stimulus
        Added to this a plot of waahb00 as an example of overcontrast responses (using Cell Plots)
        
    (Used 018 Orientation on gain to make a scatter plot of attentional modulation at preferred versus null
        orientations.  Set the criterion to at least 25 sp/s (at any ori/contrast (not oversat)/attention).
        This gave 92 cells.  Ended up not using this)
        
    For the high c50 cells, took those <15% c50 and >1.2 modulation, yielding 19 cells
    
    Used 17 Population Gain plots to plot Attended versus Ignored responses
   
    
Fake Data:

    Run 00 Make Fake to create the data files after setting the parameters at the top of the file
    Run 03 Cell Summary to make the summary file
    Run 04 Cell Fits to get the fits to the different functions
    
    To see the results of the partial correlations:
    
        Run 14 Correlations to see the correlations between the two fits
        
    To test the effects of sampliing bias:
        Ran 00 Make Fake with no attention effect and c50 and rMax random by cell [10-50]
        Ran 03 Cell Summary and 04 Cell Fits
        Ran 06 Population plots to see how many cells meet criterion
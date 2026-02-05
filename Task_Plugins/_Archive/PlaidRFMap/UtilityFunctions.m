//
//  UtilityFunctions.m
//  PlaidRFMap
//
//  Copyright (c) 2006. All rights reserved.
//

#import "UtilityFunctions.h"
#import "PlaidRFMap.h"

//#define kC50Squared            0.0225
#define kC50Squared            0.09
#define kDrivenRate            100.0
#define kSpontRate            5.0





// used in randUnitInterval()
#define kIA                    16807
#define kIM                    2147483647
#define kAM                    (1.0 / kIM)
#define kIQ                    127773
#define kIR                    2836
#define kNTAB                32
#define kNDIV                (1 + (kIM - 1) / kNTAB)
#define kEPS                1.2e-7
#define kRNMX                (1.0 - kEPS)

float randUnitInterval(long *idum) {

    int j;
    long k;
    static long iy = 0;
    static long iv[kNTAB];
    float temp;    
    
    if (*idum <= 0 || !iy) {
        if (-(*idum) < 1)
            *idum = 1;
        else *idum = -(*idum);
        
        for (j = kNTAB + 7; j >= 0; j--) {
            k = (*idum) / kIQ;
            *idum = kIA * (*idum - k * kIQ) - kIR * k;
            if (*idum < 0)
                *idum += kIM;
            if (j < kNTAB)
                iv[j] = *idum;        
        }
        iy = iv[0];    
    }
    k = (*idum) / kIQ;
    *idum = kIA * (*idum - k * kIQ) - kIR *k;
    
    if (*idum < 0)
        *idum += kIM;    
    j = (int)iy / kNDIV;
    iy = iv[j];
    iv[j] = *idum;
    
    temp = kAM * iy;

    if (temp > kRNMX)
        return kRNMX;
    else
        return temp;
}
    




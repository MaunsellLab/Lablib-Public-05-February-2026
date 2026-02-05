/*##############################################################################
#
#     file        :  ModRunLib.h
# 
#     author      :  U. Rexhausen 
#                    (c) ur_soft precision data solutions
#                    Riedstr. 22
#                    72810 Gomaringen
# 
#     date        :  06-Apr-2012
# 
#     revised     :  25-Apr-2012
#                    ulix 18-Nov-2010  unified header for all platforms
#                    ulix 13-Mar-2012  revised for current platform setup
#                    hubi 25-Apr-2012  pampered for windows include chain
#                    hubi 16-Dec-2012  moved functions from Lauch.c and
#                                      LongStr.c to here
#                                      added threading and sleep functions 
# 
#     purpose     :  support run time specific code ( big/little endian )
#                    declarations for substituted Carbon procedures
# 
#     dependencies:  remaining sytem API references in legacy code
#                    derived from p1M2.h
# 
###############################################################################*/

#ifndef ModRunLib_H
#define ModRunLib_H

// 'QT_CODE' macro is defined for all projects mixing legacy and Qt code!!      ulix
//
// In project 'Master_to_Qt' it is defined as 'QT_CODE TRUE' to pragmatize legacy code.
//	For Qt projects it is declared in QtRoot/CoreLib/platform.pri and thus generated in any Qt project via qmake.


#ifdef QT_CODE    // 
   // use new module UniMath in your projects!!!		ulix 17-Nov-2010
#endif // QT_CODE

#include <math.h> 


#ifdef WIN32         // we run on Windows, preferably in MSVC
#else                // we run on Mac, preferably in XCode
   #if QT_CODE 
      #define TARGET_API_MAC_CARBON 0
   #else
      #define TARGET_API_MAC_CARBON 1
   #endif
#endif // WIN32


#ifdef __cplusplus
extern "C" {
#endif


/* Modula-2 data types  */
typedef unsigned char                     LOC_SYSTEM;
typedef unsigned long                     BITSET;
typedef LOC_SYSTEM                        BYTE_SYSTEM;
typedef unsigned long                     WORD_SYSTEM;
typedef void*                             ADDRESS_SYSTEM;
typedef void**                            HANDLE_SYSTEM;
typedef char*                             ADDRESS;

// never use 'bool' in legacy C code, it's 4 byte in Qt and Carbon
typedef unsigned char                     BOOLEAN;
typedef int                               INTEGER;
typedef unsigned int                      CARDINAL;
typedef float                             REAL;
typedef double                            LONGREAL;

typedef   signed char                     INT8_SYSTEM;
typedef unsigned char                     ENUM_8;
typedef unsigned char                     CARD8_SYSTEM;
typedef unsigned char                     SET8_SYSTEM;

typedef   signed short                    INT16_SYSTEM;
typedef unsigned short                    ENUM_16;
typedef unsigned short                    CARD16_SYSTEM;
typedef unsigned short                    SET16_SYSTEM;
typedef unsigned short                    WORD16_SYSTEM;

typedef   signed long                     INT32_SYSTEM;
typedef unsigned long                     CARD32_SYSTEM;
typedef unsigned long                     SET32_SYSTEM;

typedef struct {unsigned char c [256];}   STR255_SYSTEM;

#ifdef WIN32
/*
   H.A.: for Windows:
   - PROC and CHAR are alrady defined in the standard Windows headers.
   Thus, they cannot be defined here as well.
*/
#else    // MAXOS
   typedef unsigned char                  CHAR;
   typedef void                           (*PROC)();
#endif   // WIN32
   

// p1 prototypes
unsigned char  _cap( unsigned char );
int            _abs_int( int );
float          _abs_real( float );
double         _abs_longreal( double );
unsigned short _shift16( unsigned short, int );
unsigned long  _shift32( unsigned long, int );
int            _div_int( int, int );
int            _mod_int( int, int );
int            _round_real( float );
int            _round_longreal( double );

#ifdef WIN32
double         remainder( double, double );
double         round( double );
double         trunc( double );
#endif   // WIN32

#ifdef WIN32
/*
    H.A.:
    - Windows API require "char*". STR255_SYSTEM is "unsigned char*", thus
      incompatible for code dealing with Windows code. This is the reason that
      we can't define _to_str255 and _from_str255 here.
    - MacOS: we can't define the 2 function otherwise we gwt hit by errors...

   H.A.:
   - we can't define _RunTime_Init here since PROC is not defined in this module,
     see comment about PROC above.
*/
#else    // MAXOS
   STR255_SYSTEM  _to_str255( unsigned char[], unsigned int );
   void           _from_str255( STR255_SYSTEM, unsigned char[], unsigned int );
   void           _RunTime_Init( PROC );
#endif   // WIN32

/*
   H.A.:
   The compiler generates 11 warnings about incompatible pointer in arg 2,
   if we define _SetIn here. No warning is given, if it is defined in ModRunLib.c

unsigned char  _SetIn( unsigned int, SET8_SYSTEM [], unsigned int );
*/

void           _BREAK( void );
void           _raise_FunctionReturnError( void );
unsigned char  IsLittleEndian( void );
void           DeactivateMathExceptions86( void );
void           Sys_Beep( int );


// WaitSeconds
//    Waits the given number of seconds. Precision is:
//    - MacOSX: nano-seconds
//    - Windows: Windows 'Performance Counter' is used.
// Note: Can be called for threads which handle GUI, i.e.,
//    which must processes messages and events.
void           WaitSeconds( double seconds_wait );


// SleepSeconds
//    Sleeps the given number of seconds. Precision is:
//    - MacOSX: nano-seconds
//    - Windows: +/- 1 time-slice, i.e. +/- 10ms (or mode...).
// Note: Should not be called for threads which handle GUI, i.e.,
//    which must processes messages and events.
void           SleepSeconds( double seconds_sleep);

/*
   H.A.:
   These 2 functions should be defined here, yet they are already defined by RealTime.c
   in its inport list generated from ModRunLib.DEF

void           SecondsToDateTime( LONGREAL seconds, DateTimeRecType* d );
double         DateTimeToSeconds( DateTimeRecType* d );
*/

double         DateTimeSecs( void );
double         ElapsedSeconds( void );
double         SecondsSinceMidnight( void );
unsigned int   Tick_Count( void );

/*
   The signature of the ThreadProcedure function must:
   - MacOSX
      void* ThreadProcedure( void* Arg )
   - Windows
      DWORD ThreadProcedure( void* Arg )
 	DWORD and void* differ in a 64-bit environment!
*/
void* ThreadStart(
      void* ThreadProcedure,
      void* arg );

void ThreadEnd(
      void* hThread,
      double wait );                   // seconds to wait

void ThreadKill( void* hThread );


/*
   H.A.: The follwing 4 functions are already defined in the p1 output.
         Defining them here would cause a dupplicate definition error.

char ApplicationStart(
      char* application,
      unsigned int max_application_chars,
      char* parameters,
      unsigned int max_parameters_chars,
      char bring_to_front );

void StrToReal(
      char* string,
      unsigned int size,
      double* value,
      unsigned char* result );

// Function RealToFloat
//    Converts real to a floating point string.
void RealToFloat(
      double value,
      unsigned int
      sig_figs,
      char* target,
      unsigned int size );

// Function RealToFixed
//    Converts real to a fixed point string.
void RealToFixed(
      double value,
      unsigned int place,
      char* target,
      unsigned int size );
*/

#ifdef __cplusplus
}
#endif


#endif /* ModRunLib_H */

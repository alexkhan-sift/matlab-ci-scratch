/* Smallest possible compiled MATLAB function. It returns the number 42. Made-up test code. */
#include "mex.h"

void mexFunction(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[])
{
    (void)nlhs; (void)nrhs; (void)prhs;
    plhs[0] = mxCreateDoubleScalar(42.0);
}

% Runs test 104 as written, then fails the job unless the totals are the expected ones.
run("t104_script.m")
disp("totals: same " + nSameP + " | works without opening the file " + nLazy + " | refused as designed " + nRefused + " | mismatch " + nBad + " | messages showing a key " + nLeak + " | file left unopened " + nSkipOK + " of " + nSkipRule)
assert(ready && nBad == 0 && nLeak == 0 && nSameP == 18 && nLazy == 3 && nRefused == 2 && nSkipRule == 8 && nSkipOK == 8, "test 104 did not give the expected totals")
disp("TEST 104 PASSED ON THIS MACHINE")

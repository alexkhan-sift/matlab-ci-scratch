% Runs test 103 as written, then fails the job unless the totals are the expected ones.
run("t103_script.m")
disp("totals: same " + nSameOK + " | both refuse " + nSameErr + " | refused as designed " + nRefused + " | mismatch " + nBad + " | messages showing a key " + nLeak)
assert(ready && nBad == 0 && nLeak == 0 && nSameOK == 15 && nSameErr == 5 && nRefused == 3, "test 103 did not give the expected totals")
disp("TEST 103 PASSED ON THIS MACHINE")

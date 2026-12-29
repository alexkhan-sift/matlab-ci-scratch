% Runs test 96 as written, then fails the job unless the totals are the expected ones.
run("t96_script.m")
disp("totals: read " + nRead + " | refused " + nRef + " | same as the Python copy " + nOK + " | different " + nBad)
assert(nBad == 0 && nOK == 155 && nRead == 65 && nRef == 90, "test 96 did not give the expected totals")
disp("TEST 96 PASSED ON THIS MACHINE")

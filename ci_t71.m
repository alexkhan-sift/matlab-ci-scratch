% Runs test 71 as written. A failure inside it is printed and does not stop the job.
disp("=== TEST 71: COPY FROM HERE ===")
try
    run("t71_script.m")
catch e
    disp("TEST 71 STOPPED ON THIS MACHINE:"); disp(getReport(e, "extended", "hyperlinks", "off"))
end
disp("=== TEST 71: TO HERE ===")

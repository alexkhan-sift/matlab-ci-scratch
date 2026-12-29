% Runs test 84 as written. A failure inside it is printed and does not stop the job.
disp("=== TEST 84: COPY FROM HERE ===")
try
    run("t84_script.m")
catch e
    disp("TEST 84 STOPPED ON THIS MACHINE:"); disp(getReport(e, "extended", "hyperlinks", "off"))
end
disp("=== TEST 84: TO HERE ===")

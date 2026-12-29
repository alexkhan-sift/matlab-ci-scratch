% Runs test 87 as written. A failure inside it is printed and does not stop the job.
disp("=== TEST 87: COPY FROM HERE ===")
try
    run("t87_script.m")
catch e
    disp("TEST 87 STOPPED ON THIS MACHINE:"); disp(getReport(e, "extended", "hyperlinks", "off"))
end
disp("=== TEST 87: TO HERE ===")

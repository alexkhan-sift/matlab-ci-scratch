% Runs test 93 as written. It only measures how long the background pool takes, so it has no pass or fail.
% A failure inside it is printed and does not stop the job.
try
    run("t93_script.m")
    disp("TEST 93 RAN TO THE END ON THIS MACHINE")
catch e
    disp("TEST 93 STOPPED ON THIS MACHINE:"); disp(getReport(e, "extended", "hyperlinks", "off"))
end

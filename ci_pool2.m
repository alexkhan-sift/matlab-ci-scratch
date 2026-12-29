% Asks MATLAB for its background pool three times in a row, in a fresh MATLAB.
% Question: when the first ask fails, does a second ask work? No key. Nothing is sent to Sift.
clearvars
disp("=== POOL TWICE: COPY FROM HERE ===")
disp("MATLAB " + version + " | machine type: " + computer)
p = []; firstWorked = false; anyWorked = false;
for k = 1:3
    try
        p = backgroundPool; anyWorked = true; if k == 1, firstWorked = true; end
        disp("ask " + k + ": worked | workers: " + p.NumWorkers)
    catch e
        p = []; disp("ask " + k + ": FAILED -> " + string(e.message))
    end
end
disp("FIRST ASK WORKED: " + string(firstWorked) + " | A LATER ASK WORKED: " + string(anyWorked))
try
    f = parfeval(p, @numel, 1, 1:3); wait(f, "finished", 120);
    disp("a tiny task on the pool: answer " + fetchOutputs(f))
catch e
    disp("a tiny task on the pool: FAILED -> " + string(e.message))
end
try
    webOnce = @() double(send(matlab.net.http.RequestMessage, matlab.net.URI("https://httpbin.org/get")).StatusCode);
    f = parfeval(p, webOnce, 1); wait(f, "finished", 120);
    disp("a web request from a pool worker: status " + fetchOutputs(f))
catch e
    disp("a web request from a pool worker: FAILED -> " + string(e.message))
end
disp("=== POOL TWICE: TO HERE ===")

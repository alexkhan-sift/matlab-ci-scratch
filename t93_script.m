clearvars
disp("MATLAB " + version)
url = "https://httpbin.org/get";
webOnce = @() double(send(matlab.net.http.RequestMessage, matlab.net.URI(url)).StatusCode);
try
    t = tic; bp = backgroundPool; tOpen = toc(t);
    disp("asking for the background pool took " + round(tOpen, 2) + " s | workers: " + bp.NumWorkers)
catch e
    disp("could not open the pool -> " + e.message)
end
try
    t = tic; f = parfeval(bp, @numel, 1, 1:3); wait(f); t1 = toc(t);
    t = tic; f = parfeval(bp, @numel, 1, 1:3); wait(f); t2 = toc(t);
    disp("FIRST tiny background task: " + round(t1, 2) + " s | SECOND, the same task: " + round(t2, 3) + " s")
catch e
    disp("STOPPED on the tiny tasks -> " + e.message)
end
try
    t = tic; fs = cell(1, 6); for k = 1:6, fs{k} = parfeval(bp, @numel, 1, 1:3); end
    for k = 1:6, wait(fs{k}); end
    disp("six tiny tasks at once: " + round(toc(t), 3) + " s")
catch e
    disp("STOPPED on the six tasks -> " + e.message)
end
try
    t = tic; c1 = webOnce(); w1 = toc(t); t = tic; c2 = webOnce(); w2 = toc(t);
    disp("web request in the ordinary way: first " + round(w1, 2) + " s (status " + c1 + ") | second " + round(w2, 2) + " s (status " + c2 + ")")
catch e
    disp("STOPPED on the ordinary web requests -> " + e.message)
end
try
    t = tic; f = parfeval(bp, webOnce, 1); wait(f, "finished", 60); b1 = toc(t); s1 = "error"; if isempty(f.Error), s1 = string(fetchOutputs(f)); end
    t = tic; f = parfeval(bp, webOnce, 1); wait(f, "finished", 60); b2 = toc(t); s2 = "error"; if isempty(f.Error), s2 = string(fetchOutputs(f)); end
    disp("web request on a background worker: first " + round(b1, 2) + " s (status " + s1 + ") | second " + round(b2, 2) + " s (status " + s2 + ")")
catch e
    disp("STOPPED on the background web requests -> " + e.message)
end
try
    t = tic; fs = cell(1, 6); for k = 1:6, fs{k} = parfeval(bp, webOnce, 1); end
    for k = 1:6, wait(fs{k}, "finished", 60); end
    disp("six web requests at once on the pool: " + round(toc(t), 2) + " s")
catch e
    disp("STOPPED on the six web requests -> " + e.message)
end
clear f fs
disp("Done.")

% Basic check for automated runs: MATLAB starts, arithmetic works, web requests work.
% No key. Nothing is sent to Sift. Web requests go to public test sites only.
disp("=== COPY FROM HERE ===")
disp("MATLAB " + version + " | machine type: " + computer)
webOK = false;
try
    v = ver; disp("products installed: " + strjoin(string({v.Name}), ", "))
catch e
    disp("could not list products -> " + e.message)
end
try
    disp("Java available: " + string(usejava("jvm")) + " | desktop window: " + string(usejava("desktop")) + " | started in batch mode: " + string(batchStartupOptionUsed))
catch e
    disp("could not check Java or batch mode -> " + e.message)
end
try
    disp("license test for Parallel Computing Toolbox: " + license("test", "Distrib_Computing_Toolbox") + " | getCurrentJob exists: " + exist("getCurrentJob") + " | cores: " + feature("numcores") + " | computation threads: " + maxNumCompThreads)
catch e
    disp("could not read the license or core details -> " + e.message)
end
sites = ["https://httpbin.org/get", "https://www.mathworks.com"];
for k = 1:numel(sites)
    try
        r = send(matlab.net.http.RequestMessage, matlab.net.URI(sites(k)));
        disp("web request to " + sites(k) + " -> status " + double(r.StatusCode))
        webOK = webOK || double(r.StatusCode) == 200;
    catch e
        disp("web request to " + sites(k) + " -> FAILED: " + e.message)
    end
end
try
    h = matlab.net.http.HeaderField("Authorization", "Bearer FAKE-TOKEN");
    r = send(matlab.net.http.RequestMessage(matlab.net.http.RequestMethod.GET, h), matlab.net.URI("https://httpbin.org/headers"));
    arrived = false;
    try, arrived = string(r.Body.Data.headers.Authorization) == "Bearer FAKE-TOKEN"; catch, end
    disp("web request with a made-up Authorization header -> status " + double(r.StatusCode) + " | header arrived at the test site: " + string(arrived))
catch e
    disp("web request with a header -> FAILED: " + e.message)
end
disp("--- background pool, step by step ---")
p = [];
try
    p = backgroundPool; disp("pool step 1, ask for the pool: worked")
catch e
    disp("pool step 1, ask for the pool: FAILED"); disp(getReport(e, "extended", "hyperlinks", "off"))
end
try
    disp("pool step 2, count the workers: " + p.NumWorkers)
catch e
    disp("pool step 2, count the workers: FAILED"); disp(getReport(e, "extended", "hyperlinks", "off"))
end
try
    f = parfeval(p, @numel, 1, 1:3); wait(f, "finished", 120);
    disp("pool step 3, a tiny task: answer " + fetchOutputs(f))
catch e
    disp("pool step 3, a tiny task: FAILED"); disp(getReport(e, "extended", "hyperlinks", "off"))
end
try
    webOnce = @() double(send(matlab.net.http.RequestMessage, matlab.net.URI("https://httpbin.org/get")).StatusCode);
    f = parfeval(p, webOnce, 1); wait(f, "finished", 120);
    disp("pool step 4, a web request from a worker: status " + fetchOutputs(f))
catch e
    disp("pool step 4, a web request from a worker: FAILED"); disp(getReport(e, "extended", "hyperlinks", "off"))
end
disp("arithmetic works: " + string(1 + 1 == 2))
disp("AT LEAST ONE WEB REQUEST WORKED: " + string(webOK))
disp("=== TO HERE ===")
assert(1 + 1 == 2, "arithmetic failed")
assert(webOK, "no web request succeeded")

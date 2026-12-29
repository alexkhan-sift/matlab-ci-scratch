% Basic check for automated runs: MATLAB starts, arithmetic works, web requests work.
% No key. Nothing is sent to Sift. Web requests go to public test sites only.
disp("=== COPY FROM HERE ===")
disp("MATLAB " + version + " | machine type: " + computer)
webOK = false; poolWorkers = NaN; poolWeb = NaN;
try
    v = ver; disp("products installed: " + strjoin(string({v.Name}), ", "))
catch e
    disp("could not list products -> " + e.message)
end
try
    disp("Java available: " + string(usejava("jvm")))
catch e
    disp("could not check Java -> " + e.message)
end
try
    disp("license test for Parallel Computing Toolbox: " + license("test", "Distrib_Computing_Toolbox"))
catch e
    disp("could not test the license -> " + e.message)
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
    r = send(matlab.net.http.RequestMessage("GET", h), matlab.net.URI("https://httpbin.org/headers"));
    disp("web request with a made-up Authorization header -> status " + double(r.StatusCode))
catch e
    disp("web request with a header -> FAILED: " + e.message)
end
try
    p = backgroundPool; poolWorkers = p.NumWorkers;
    disp("background pool workers: " + poolWorkers)
    webOnce = @() double(send(matlab.net.http.RequestMessage, matlab.net.URI("https://httpbin.org/get")).StatusCode);
    f = parfeval(p, webOnce, 1); wait(f, "finished", 120); poolWeb = fetchOutputs(f);
    disp("web request from a background worker -> status " + poolWeb)
catch e
    disp("background pool -> FAILED: " + e.message)
end
disp("arithmetic works: " + string(1 + 1 == 2))
disp("AT LEAST ONE WEB REQUEST WORKED: " + string(webOK))
disp("=== TO HERE ===")
assert(1 + 1 == 2, "arithmetic failed")
assert(webOK, "no web request succeeded")

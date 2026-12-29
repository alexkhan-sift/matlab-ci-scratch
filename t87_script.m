clearvars
disp("MATLAB " + version)
url = "https://httpbin.org/delay/2"; n = 6; tSeq = NaN;
disp("Each request asks a public test site to wait 2 seconds before replying. " + n + " requests per method. No key, nothing sent to Sift.")

disp(" "); disp("===== 1  WHAT THIS PC HAS =====")
try, v = ver("parallel"); disp("Parallel Computing Toolbox installed: " + string(~isempty(v))); catch e, disp("could not check the toolbox -> " + e.message); end
try, disp("licensed to use it: " + string(logical(license("test", "Distrib_Computing_Toolbox")))); catch e, disp("could not check the license -> " + e.message); end
try, bp = backgroundPool; disp("background pool workers: " + bp.NumWorkers); catch e, disp("could not open the background pool -> " + e.message); end
try, disp("Java inside MATLAB: " + string(version("-java"))); catch e, disp("could not read the Java version -> " + e.message); end
try, disp(".NET usable from MATLAB: " + string(NET.isNETSupported)); catch e, disp("could not check .NET -> " + e.message); end
try
    [st, out] = system("curl --version"); firstLine = strtrim(extractBefore(string(out) + newline, newline));
    disp("curl on this PC: exit code " + st + " | " + firstLine)
catch e
    disp("could not check curl -> " + e.message)
end

disp(" "); disp("===== 2  ONE AT A TIME (what the TDD proposes now) =====")
try
    t = tic; nOk = 0;
    for k = 1:n
        r = send(matlab.net.http.RequestMessage, matlab.net.URI(url)); nOk = nOk + (double(r.StatusCode) == 200);
    end
    tSeq = toc(t);
    disp("returned 200: " + nOk + " of " + n + " | took " + round(tSeq, 1) + " s")
catch e
    disp("STOPPED -> " + e.message)
end

disp(" "); disp("===== 3  MATLAB's background pool (in base MATLAB, no toolbox needed to call it) =====")
try
    fn = @(u) double(send(matlab.net.http.RequestMessage, matlab.net.URI(u)).StatusCode);
    t = tic; futs = cell(1, n);
    for k = 1:n, futs{k} = parfeval(backgroundPool, fn, 1, url); end
    nOk = 0; firstErr = "";
    for k = 1:n
        finished = wait(futs{k}, "finished", 60);
        if ~finished
            if firstErr == "", firstErr = "a request did not finish within 60 seconds"; end
            cancel(futs{k});
        elseif isempty(futs{k}.Error)
            nOk = nOk + (fetchOutputs(futs{k}) == 200);
        elseif firstErr == ""
            firstErr = string(futs{k}.Error.message);
        end
    end
    tBg = toc(t);
    disp("returned 200: " + nOk + " of " + n + " | took " + round(tBg, 1) + " s | times faster than one at a time: " + round(tSeq / tBg, 1))
    if firstErr ~= "", disp("   first error from a background request: " + firstErr); end
catch e
    disp("STOPPED -> " + e.message)
end

disp(" "); disp("===== 4  Java's own web client, called from MATLAB (no toolbox, no extra files) =====")
try
    client = javaMethod("newHttpClient", "java.net.http.HttpClient");
    builder = javaMethod("newBuilder", "java.net.http.HttpRequest", java.net.URI(char(url)));
    req = builder.build();
    handler = javaMethod("ofString", "java.net.http.HttpResponse$BodyHandlers");
    t = tic; futs = cell(1, n); nOk = 0;
    for k = 1:n, futs{k} = client.sendAsync(req, handler); end
    for k = 1:n, resp = futs{k}.get(); nOk = nOk + (double(resp.statusCode()) == 200); end
    tJava = toc(t);
    disp("returned 200: " + nOk + " of " + n + " | took " + round(tJava, 1) + " s | times faster than one at a time: " + round(tSeq / tJava, 1))
catch e
    disp("NOT AVAILABLE OR STOPPED -> " + e.message)
end

disp(" "); disp("===== 5  .NET's web client, called from MATLAB (no toolbox, no extra files) =====")
try
    NET.addAssembly("System.Net.Http");
    netClient = System.Net.Http.HttpClient;
    t = tic; tasks = cell(1, n); nOk = 0;
    for k = 1:n, tasks{k} = netClient.GetAsync(char(url)); end
    for k = 1:n, resp = tasks{k}.Result; nOk = nOk + (string(char(resp.StatusCode.ToString())) == "OK"); end
    tNet = toc(t);
    disp("returned OK: " + nOk + " of " + n + " | took " + round(tNet, 1) + " s | times faster than one at a time: " + round(tSeq / tNet, 1))
catch e
    disp("NOT AVAILABLE OR STOPPED -> " + e.message)
end

disp(" "); disp("===== 6  The curl program, started from MATLAB =====")
try
    if ispc, sink = "NUL"; else, sink = "/dev/null"; end
    parts = "";
    for k = 1:n, parts = parts + " -o " + sink + " " + url; end
    cmd = "curl --parallel --parallel-max " + n + " -s -w ""%{http_code} """ + parts;
    t = tic; [st, out] = system(cmd); tCurl = toc(t);
    nOk = numel(regexp(char(out), '\<200\>'));
    disp("exit code " + st + " | returned 200: " + nOk + " of " + n + " | took " + round(tCurl, 1) + " s | times faster than one at a time: " + round(tSeq / tCurl, 1))
    if nOk ~= n, shown = char(out); disp("   what curl printed: " + string(shown(1:min(end, 300)))); end
catch e
    disp("NOT AVAILABLE OR STOPPED -> " + e.message)
end
disp(" "); disp("Done.")

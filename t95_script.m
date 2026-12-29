clearvars
disp("MATLAB " + version)
q = string(char(34)); ap = string(char(39)); nl = string(newline); crlf = string(char([13 10]));
U = "https://api.example.com"; uriLine = "rest_uri = " + q + U + q + nl;
workDir = fullfile(tempdir, "sift_t95"); haveTb = false;
S = struct("name", {}, "text", {}, "bom", {}, "profile", {}, "key", {}, "wantKey", {}, "wantUri", {});
addCase = @(S, name, text, bom, profile, key, wantKey, wantUri) [S, struct("name", name, "text", text, "bom", bom, "profile", profile, "key", key, "wantKey", wantKey, "wantUri", wantUri)];
base = "[default]" + nl + "grpc_uri = " + q + "grpc-api.example.com:443" + q + nl + uriLine + "api_key = " + q + "FAKE-KEY-1" + q + nl + nl + "[staging]" + nl + "rest_uri = " + q + "https://staging.example.com" + q + nl + "api_key = " + q + "FAKE-KEY-2" + q + nl;
S = addCase(S, "01 plain file, default profile", base, false, "default", "api_key", "FAKE-KEY-1", U);
S = addCase(S, "02 plain file, second profile", base, false, "staging", "api_key", "FAKE-KEY-2", "https://staging.example.com");
S = addCase(S, "03 comments and blank lines", "# a comment" + nl + nl + "[default] # after a header" + nl + "api_key = " + q + "FAKE-KEY-3" + q + "   # after a value" + nl + nl + uriLine, false, "default", "api_key", "FAKE-KEY-3", U);
S = addCase(S, "04 single-quoted values", "[default]" + nl + "api_key = " + ap + "FAKE-KEY-4" + ap + nl + "rest_uri = " + ap + U + ap + nl, false, "default", "api_key", "FAKE-KEY-4", U);
S = addCase(S, "05 odd spacing and tabs", "[ default ]" + nl + "api_key=" + q + "FAKE-KEY-5" + q + nl + sprintf('\t') + "rest_uri" + sprintf('\t') + "=   " + q + U + q + "  " + nl, false, "default", "api_key", "FAKE-KEY-5", U);
S = addCase(S, "06 Windows line endings", replace(base, nl, crlf), false, "default", "api_key", "FAKE-KEY-1", U);
S = addCase(S, "07 byte-order mark at the start", base, true, "default", "api_key", "FAKE-KEY-1", U);
S = addCase(S, "08 escapes inside a value", "[default]" + nl + "api_key = " + q + "FAKE\" + q + "KEY\u00e9-8" + q + nl + uriLine, false, "default", "api_key", "FAKE" + q + "KEY" + string(char(233)) + "-8", U);
S = addCase(S, "09 a # inside a value", "[default]" + nl + "api_key = " + q + "FAKE#KEY-9" + q + nl + uriLine, false, "default", "api_key", "FAKE#KEY-9", U);
S = addCase(S, "10 an = inside a value", "[default]" + nl + "api_key = " + q + "FAKE=KEY=10" + q + nl + uriLine, false, "default", "api_key", "FAKE=KEY=10", U);
S = addCase(S, "11 profile name with a dash", "[prod-eu]" + nl + "api_key = " + q + "FAKE-KEY-11" + q + nl + uriLine, false, "prod-eu", "api_key", "FAKE-KEY-11", U);
S = addCase(S, "12 profile name in quotes, with a space", "[" + q + "my profile" + q + "]" + nl + "api_key = " + q + "FAKE-KEY-12" + q + nl + uriLine, false, "my profile", "api_key", "FAKE-KEY-12", U);
S = addCase(S, "13 profile written on one line", "default = { api_key = " + q + "FAKE-KEY-13" + q + ", rest_uri = " + q + U + q + " }" + nl, false, "default", "api_key", "FAKE-KEY-13", U);
S = addCase(S, "14 dotted names", "default.api_key = " + q + "FAKE-KEY-14" + q + nl + "default.rest_uri = " + q + U + q + nl, false, "default", "api_key", "FAKE-KEY-14", U);
S = addCase(S, "15 triple-quoted value", "[default]" + nl + "api_key = " + q + q + q + "FAKE-KEY-15" + q + q + q + nl + uriLine, false, "default", "api_key", "FAKE-KEY-15", U);
S = addCase(S, "16 older spelling: apikey", "[default]" + nl + "apikey = " + q + "FAKE-KEY-16" + q + nl + uriLine, false, "default", "apikey", "FAKE-KEY-16", U);
S = addCase(S, "17 key missing from the profile", "[default]" + nl + uriLine, false, "default", "api_key", "<none>", U);
S = addCase(S, "18 profile missing from the file", base, false, "nosuch", "api_key", "<none>", "<none>");
S = addCase(S, "19 empty file", "", false, "default", "api_key", "<none>", "<none>");
S = addCase(S, "20 value is a number, not text", "[default]" + nl + "api_key = 12345" + nl + uriLine, false, "default", "api_key", "<not text>", U);
S = addCase(S, "21 NOT VALID: closing quote missing", "[default]" + nl + "api_key = " + q + "FAKE-KEY-21" + nl + uriLine, false, "default", "api_key", "<error>", "<error>");
S = addCase(S, "22 NOT VALID: same key twice", "[default]" + nl + "api_key = " + q + "FAKE-KEY-22a" + q + nl + "api_key = " + q + "FAKE-KEY-22b" + q + nl + uriLine, false, "default", "api_key", "<error>", "<error>");

disp(" "); disp("===== 1  WHAT THIS MATLAB HAS =====")
try
    w = string(which("readtoml")); haveTb = strlength(w) > 0;
    disp("readtoml command found: " + string(haveTb) + " | inside MATLAB's own folder: " + string(haveTb && startsWith(w, string(matlabroot))))
    if haveTb, parts = split(w, filesep); disp("   where: ...\" + strjoin(parts(max(1, end - 3):end), "\")); end
catch e
    disp("could not look for readtoml -> " + e.message)
end
try
    T = matlab.addons.installedAddons; hit = contains(lower(string(T.Name)), "toml");
    if any(hit), for r = find(hit)', disp("add-on installed: " + string(T.Name(r)) + " | version " + string(T.Version(r))); end, else, disp("no installed add-on has TOML in its name"); end
catch e
    disp("could not list add-ons -> " + e.message)
end
try, disp("Java available to MATLAB: " + string(usejava("jvm"))); catch e, disp("could not check Java -> " + e.message); end

disp(" "); disp("===== 2  WRITE " + numel(S) + " MADE-UP SETTINGS FILES (fake keys only) =====")
try
    if ~isfolder(workDir), mkdir(workDir); end
    for k = 1:numel(S)
        bytes = unicode2native(char(S(k).text), 'UTF-8'); if S(k).bom, bytes = [uint8([239 187 191]), bytes]; end
        fid = fopen(fullfile(workDir, "t" + k + ".toml"), 'w'); fwrite(fid, bytes); fclose(fid);
    end
    disp("WROTE: " + numel(dir(fullfile(workDir, "*.toml"))) + " files in " + workDir)
catch e
    disp("STOPPED in step 2 -> " + e.message)
end

disp(" "); disp("===== 3  READ EACH FILE TWO WAYS and compare with what the file really says =====")
disp("OK = right value. REFUSED = the small reader said it cannot read this file (safe). WRONG = a wrong value (not safe).")
nTbOK = 0; nMiOK = 0; nMiRef = 0; nMiWrong = 0; tbTimes = zeros(1, numel(S)); miTimes = zeros(1, numel(S));
for k = 1:numel(S)
    f = fullfile(workDir, "t" + k + ".toml"); want = [S(k).wantKey, S(k).wantUri];
    tb = ["<not installed>", "<not installed>"]; mi = ["<none>", "<none>"];
    if haveTb
        try
            t = tic; d = readtoml(f); tbTimes(k) = toc(t); tb = ["<none>", "<none>"]; names = [S(k).key, "rest_uri"];
            for j = 1:2
                try, v = d.(S(k).profile).(names(j)); if isstring(v) || ischar(v), tb(j) = string(v); else, tb(j) = "<not text>"; end, catch, end
            end
        catch
            tb = ["<error>", "<error>"];
        end
    end
    try
        t = tic;
        fid = fopen(f, 'r'); b = fread(fid, [1 Inf], '*uint8'); fclose(fid);
        if numel(b) >= 3 && isequal(b(1:3), uint8([239 187 191])), b = b(4:end); end
        rows = splitlines(string(native2unicode(b, 'UTF-8'))); cur = ""; seen = strings(0, 1); vals = strings(0, 1);
        for i = 1:numel(rows)
            s = char(strip(rows(i)));
            if isempty(s) || s(1) == '#', continue, end
            h = regexp(s, '^\[\s*([A-Za-z0-9_-]+)\s*\]\s*(#.*)?$', 'tokens', 'once');
            if isempty(h), h = regexp(s, '^\[\s*"([^"\\]*)"\s*\]\s*(#.*)?$', 'tokens', 'once'); end
            if ~isempty(h), cur = string(h{1}); continue, end
            kv = regexp(s, '^([A-Za-z0-9_-]+)\s*=\s*"([^"\\]*)"\s*(#.*)?$', 'tokens', 'once');
            if isempty(kv), kv = regexp(s, '^([A-Za-z0-9_-]+)\s*=\s*''([^'']*)''\s*(#.*)?$', 'tokens', 'once'); end
            if isempty(kv), error("mini:unsupported", "line %d is not a form the small reader accepts", i); end
            id = cur + "|" + string(kv{1});
            if any(seen == id), error("mini:duplicate", "line %d repeats a name", i); end
            seen(end + 1) = id; vals(end + 1) = string(kv{2}); %#ok<SAGROW>
        end
        names = [S(k).key, "rest_uri"];
        for j = 1:2, at = find(seen == S(k).profile + "|" + names(j), 1); if ~isempty(at), mi(j) = vals(at); end, end
        miTimes(k) = toc(t);
    catch
        mi = ["<refused>", "<refused>"];
    end
    tbVerdict = "WRONG"; if isequal(tb, want), tbVerdict = "OK"; nTbOK = nTbOK + 1; elseif ~haveTb, tbVerdict = "-"; end
    if all(mi == "<refused>"), miVerdict = "REFUSED"; nMiRef = nMiRef + 1; elseif isequal(mi, want), miVerdict = "OK"; nMiOK = nMiOK + 1; else, miVerdict = "WRONG"; nMiWrong = nMiWrong + 1; end
    disp(S(k).name + " | file says key: " + want(1) + " | toolbox: " + tb(1) + " (" + tbVerdict + ") | small reader: " + mi(1) + " (" + miVerdict + ")")
    if tbVerdict == "WRONG" || miVerdict == "WRONG", disp("      address: file says " + want(2) + " | toolbox " + tb(2) + " | small reader " + mi(2)); end
end

disp(" "); disp("===== 4  TOTALS =====")
disp("toolbox: right on " + nTbOK + " of " + numel(S))
disp("small reader: right on " + nMiOK + " | refused " + nMiRef + " | WRONG " + nMiWrong)
disp("SMALL READER NEVER GAVE A WRONG VALUE: " + string(nMiWrong == 0))
if haveTb, disp("toolbox time per file: first " + round(tbTimes(1), 3) + " s | typical " + round(median(tbTimes(2:end)), 4) + " s"); end
disp("small reader time per file: first " + round(miTimes(1), 3) + " s | typical " + round(median(miTimes(2:end)), 4) + " s")

disp(" "); disp("===== 5  CLEAN UP: remove the made-up files =====")
try
    delete(fullfile(workDir, "t*.toml")); if isfolder(workDir), rmdir(workDir); end
    disp("folder still there: " + string(isfolder(workDir)))
catch e
    disp("could not clean up -> " + e.message + " | you can delete this folder by hand: " + workDir)
end
disp(" "); disp("Done.")

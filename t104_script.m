clearvars
disp("MATLAB " + version)
q = string(char(34)); nl = string(newline);
U = "https://api.example.com"; S = "https://staging.example.com"; G = "grpc-api.example.com:443";
work = fullfile(tempdir, "sift_t104"); ready = false; onPath = false;
top = "grpc_uri = " + q + G + q + nl + "rest_uri = " + q + U + q + nl + "app_uri = " + q + "https://app.example.com" + q + nl + "api_key = " + q + "FAKE-KEY-TOP" + q + nl;
stg = nl + "[staging]" + nl + "grpc_uri = " + q + G + q + nl + "rest_uri = " + q + S + q + nl + "api_key = " + q + "FAKE-KEY-STG" + q + nl;
fileNo = [1, 6, 11, 15]; T = strings(1, 4);
T(1) = top + stg;
T(2) = top + replace(stg, "api_key = " + q + "FAKE-KEY-STG" + q + nl, "");
T(3) = top + "timeout = 30" + nl + stg;
T(4) = "rest_uri = " + q + U + q + nl + "api_key = " + q + "FAKE-SECRET-XYZ" + nl + stg;
wantLen = [251, 226, 264, 179];
wantSum = [2604743, 2181846, 2873039, 1314886];
% Each row of A: file number (0 = no file), Profile= option, ApiKey= option, RestUri= option, key in the environment,
% address in the environment, SIFT_PROFILE, how it compares with Sift's Python client, then what this login should return:
% status, key, address, where the key came from, where the address came from, whether the file was opened (1/0),
% a plain description of the case, and what the Python client did.
A = ["1", "", "", "", "", "", "", "same", "ok", "FAKE-KEY-TOP", "https://api.example.com", "default", "default", "1", "usual file | options: none | environment: empty", "key from default, address from default";
    "1", "", "", "", "FAKE-ENV-KEY", "https://env.example.com", "", "same", "ok", "FAKE-ENV-KEY", "https://env.example.com", "env", "env", "0", "usual file | options: none | environment: key + address", "key from env, address from env";
    "1", "", "", "", "FAKE-ENV-KEY", "", "", "same", "ok", "FAKE-ENV-KEY", "https://api.example.com", "env", "default", "1", "usual file | options: none | environment: key", "key from env, address from default";
    "1", "staging", "", "", "FAKE-ENV-KEY", "https://env.example.com", "", "same", "ok", "FAKE-KEY-STG", "https://staging.example.com", "profile:staging", "profile:staging", "1", "usual file | options: Profile=staging | environment: key + address", "key from profile:staging, address from profile:staging";
    "1", "", "", "", "FAKE-ENV-KEY", "https://env.example.com", "staging", "same", "ok", "FAKE-ENV-KEY", "https://env.example.com", "env", "env", "0", "usual file | options: none | environment: key + address + SIFT_PROFILE=staging", "key from env, address from env";
    "1", "", "", "", "", "", "staging", "same", "ok", "FAKE-KEY-STG", "https://staging.example.com", "profile:staging", "profile:staging", "1", "usual file | options: none | environment: SIFT_PROFILE=staging", "key from profile:staging, address from profile:staging";
    "1", "", "", "", "FAKE-ENV-KEY", "", "staging", "same", "ok", "FAKE-ENV-KEY", "https://staging.example.com", "env", "profile:staging", "1", "usual file | options: none | environment: key + SIFT_PROFILE=staging", "key from env, address from profile:staging";
    "1", "staging", "FAKE-ARG-KEY", "https://arg.example.com", "", "", "", "same", "ok", "FAKE-ARG-KEY", "https://arg.example.com", "arg", "arg", "0", "usual file | options: Profile=staging ApiKey= RestUri= | environment: empty", "key from arg, address from arg";
    "1", "staging", "FAKE-ARG-KEY", "", "", "", "", "same", "ok", "FAKE-ARG-KEY", "https://staging.example.com", "arg", "profile:staging", "1", "usual file | options: Profile=staging ApiKey= | environment: empty", "key from arg, address from profile:staging";
    "1", "staging", "", "https://arg.example.com", "", "", "", "same", "ok", "FAKE-KEY-STG", "https://arg.example.com", "profile:staging", "arg", "1", "usual file | options: Profile=staging RestUri= | environment: empty", "key from profile:staging, address from arg";
    "6", "staging", "", "", "FAKE-ENV-KEY", "", "", "same", "ok", "FAKE-ENV-KEY", "https://staging.example.com", "env", "profile:staging", "1", "staging has no key | options: Profile=staging | environment: key", "key from env, address from profile:staging";
    "6", "staging", "", "", "", "", "", "same", "ok", "", "https://staging.example.com", "unset", "profile:staging", "1", "staging has no key | options: Profile=staging | environment: empty", "key from unset, address from profile:staging";
    "1", "nosuch", "", "", "FAKE-ENV-KEY", "https://env.example.com", "", "same", "error", "", "", "unset", "unset", "1", "usual file | options: Profile=nosuch | environment: key + address", "error";
    "1", "", "", "", "FAKE-ENV-KEY", "https://env.example.com", "nosuch", "lazy", "ok", "FAKE-ENV-KEY", "https://env.example.com", "env", "env", "0", "usual file | options: none | environment: key + address + SIFT_PROFILE=nosuch", "error";
    "1", "", "FAKE-ARG-KEY", "https://arg.example.com", "", "", "nosuch", "lazy", "ok", "FAKE-ARG-KEY", "https://arg.example.com", "arg", "arg", "0", "usual file | options: ApiKey= RestUri= | environment: SIFT_PROFILE=nosuch", "error";
    "15", "", "", "", "FAKE-ENV-KEY", "https://env.example.com", "", "lazy", "ok", "FAKE-ENV-KEY", "https://env.example.com", "env", "env", "0", "broken file | options: none | environment: key + address", "error";
    "15", "", "", "", "", "", "", "same", "error", "", "", "unset", "unset", "1", "broken file | options: none | environment: empty", "error";
    "11", "", "", "", "FAKE-ENV-KEY", "https://env.example.com", "", "same", "ok", "FAKE-ENV-KEY", "https://env.example.com", "env", "env", "0", "valid but unusual file | options: none | environment: key + address", "key from env, address from env";
    "11", "", "", "", "", "", "", "refuse", "error", "", "", "unset", "unset", "1", "valid but unusual file | options: none | environment: empty", "key from default, address from default";
    "11", "", "", "", "FAKE-ENV-KEY", "", "", "refuse", "error", "", "", "unset", "unset", "1", "valid but unusual file | options: none | environment: key", "key from env, address from default";
    "0", "", "", "", "FAKE-ENV-KEY", "https://env.example.com", "", "same", "ok", "FAKE-ENV-KEY", "https://env.example.com", "env", "env", "0", "no file | options: none | environment: key + address", "key from env, address from env";
    "0", "", "", "", "", "", "", "same", "ok", "", "", "unset", "unset", "0", "no file | options: none | environment: empty", "key from unset, address from unset";
    "0", "staging", "", "", "", "", "", "same", "error", "", "", "unset", "unset", "0", "no file | options: Profile=staging | environment: empty", "error"];
fn = [
"function [status, key, uri, keySrc, uriSrc, opened, msg] = sift_t104_login(apiKey, restUri, profile, envKey, envUri, envProfile, file)"
"status = 'ok'; opened = false; msg = '';"
"out = {'', ''}; src = {'unset', 'unset'};"
"try"
"    explicit = ~isempty(profile);"
"    if explicit, prof = profile; else, prof = envProfile; end"
"    args = {apiKey, restUri}; envv = {envKey, envUri};"
"    for j = 1:2, if ~isempty(args{j}), out{j} = args{j}; src{j} = 'arg'; end, end"
"    if ~explicit"
"        for j = 1:2, if isempty(out{j}) && ~isempty(envv{j}), out{j} = envv{j}; src{j} = 'env'; end, end"
"    end"
"    if isempty(out{1}) || isempty(out{2})"
"        [fv, fsrc, opened] = fileLayer(file, prof);"
"        for j = 1:2, if isempty(out{j}) && ~isempty(fv{j}), out{j} = fv{j}; src{j} = fsrc; end, end"
"    end"
"    if explicit"
"        for j = 1:2, if isempty(out{j}) && ~isempty(envv{j}), out{j} = envv{j}; src{j} = 'env'; end, end"
"    end"
"catch e"
"    status = 'error'; msg = e.message; out = {'', ''}; src = {'unset', 'unset'};"
"end"
"key = out{1}; uri = out{2}; keySrc = src{1}; uriSrc = src{2};"
"end"
""
"function [fv, fsrc, opened] = fileLayer(file, prof)"
"fv = {'', ''}; opened = false;"
"if isempty(prof), fsrc = 'default'; else, fsrc = ['profile:' prof]; end"
"if ~isfile(file)"
"    if ~isempty(prof), error('sift:credentials', 'Profile ''%s'' was requested, but there is no Sift settings file at %s.', prof, file); end"
"    return"
"end"
"fid = fopen(file, 'r'); b = fread(fid, [1 Inf], '*uint8'); fclose(fid); opened = true;"
"[heads, tbl, keys, vals] = parseSettings(b, file);"
"if isempty(prof)"
"    want = 0;"
"else"
"    want = find(strcmp(heads, prof), 1);"
"    if isempty(want)"
"        if isempty(heads), listed = '(none)'; else, listed = strjoin(heads, ', '); end"
"        error('sift:credentials', 'Profile ''%s'' was not found in %s. Profiles defined there: %s.', prof, file, listed);"
"    end"
"end"
"fv{1} = pick(tbl, keys, vals, want, {'api_key', 'apikey'});"
"fv{2} = pick(tbl, keys, vals, want, {'rest_uri'});"
"end"
""
"function v = pick(tbl, keys, vals, want, names)"
"v = '';"
"for n = 1:numel(names)"
"    at = find(tbl == want & strcmp(keys, names{n}), 1);"
"    if ~isempty(at) && ~isempty(vals{at}), v = vals{at}; return, end"
"end"
"end"
""
"function [heads, tbl, keys, vals] = parseSettings(b, file)"
"heads = {}; tbl = zeros(1, 0); keys = {}; vals = {};"
"if numel(b) >= 2 && ((b(1) == 255 && b(2) == 254) || (b(1) == 254 && b(2) == 255)), refuse(file, 0, 'the file is saved as UTF-16. Save it as UTF-8'); end"
"if numel(b) >= 3 && isequal(b(1:3), uint8([239 187 191])), refuse(file, 0, 'the file starts with a byte-order mark. Save it as UTF-8 without one'); end"
"txt = native2unicode(b, 'UTF-8'); txt = strrep(txt, char([13 10]), char(10));"
"if any(txt == char(13)), refuse(file, 0, 'it has line endings this SDK does not read'); end"
"if isempty(txt), rows = {''}; else, rows = strsplit(txt, char(10), 'CollapseDelimiters', false); end"
"cur = 0;"
"for i = 1:numel(rows)"
"    raw = rows{i};"
"    if any((raw < 32 & raw ~= 9) | raw == 127), refuse(file, i, 'it holds a control character'); end"
"    s = regexprep(raw, '^[ \t]+|[ \t]+$', '');"
"    if isempty(s) || s(1) == '#', continue, end"
"    h = regexp(s, '^\[[ \t]*([A-Za-z0-9_-]+)[ \t]*\][ \t]*(#.*)?$', 'tokens', 'once');"
"    if isempty(h), h = regexp(s, '^\[[ \t]*""([^""\\]+)""[ \t]*\][ \t]*(#.*)?$', 'tokens', 'once'); end"
"    if ~isempty(h)"
"        if any(strcmp(heads, h{1})), refuse(file, i, 'a profile name is used twice'); end"
"        heads{end + 1} = h{1}; cur = numel(heads); continue"
"    end"
"    kv = regexp(s, '^([A-Za-z0-9_-]+)[ \t]*=[ \t]*""([^""\\]*)""[ \t]*(#.*)?$', 'tokens', 'once');"
"    if isempty(kv), kv = regexp(s, '^([A-Za-z0-9_-]+)[ \t]*=[ \t]*''([^'']*)''[ \t]*(#.*)?$', 'tokens', 'once'); end"
"    if isempty(kv), refuse(file, i, 'it is not in a form this SDK reads'); end"
"    if any(tbl == cur & strcmp(keys, kv{1})), refuse(file, i, 'a setting name is used twice'); end"
"    tbl(end + 1) = cur; keys{end + 1} = kv{1}; vals{end + 1} = kv{2};"
"end"
"if any(ismember(keys(tbl == 0), heads)), refuse(file, 0, 'a name is used both as a setting and as a profile'); end"
"end"
""
"function refuse(file, lineNo, why)"
"if lineNo > 0, where = sprintf('line %d: ', lineNo); else, where = ''; end"
"error('sift:credentials', 'Cannot read the Sift settings file %s. %s%s. Nothing was read from it. Fix the file with sift-cli, or set SIFT_API_KEY and SIFT_REST_URI instead.', file, where, why);"
"end"
];

disp(" "); disp("===== 1  WRITE 4 MADE-UP SETTINGS FILES AND THE LOGIN FUNCTION, and check the files are the ones Python read =====")
try
    if isfolder(work), rmdir(work, 's'); end
    mkdir(work); nSame = 0;
    for k = 1:4
        b = unicode2native(char(T(k)), 'UTF-8');
        fid = fopen(fullfile(work, "f" + fileNo(k) + ".toml"), 'w'); fwrite(fid, b); fclose(fid);
        nSame = nSame + (numel(b) == wantLen(k) && mod(sum(double(b) .* (1:numel(b))), 1000000007) == wantSum(k));
    end
    writelines(fn, fullfile(work, "sift_t104_login.m"));
    addpath(work); onPath = true;
    ready = nSame == 4 && exist("sift_t104_login", "file") == 2;
    disp("files identical to the ones Python read: " + nSame + " of 4 | login function in place: " + string(exist("sift_t104_login", "file") == 2))
    disp("Nothing here reads your real environment variables or your real settings file. Every value is passed in by the script.")
catch e
    disp("STOPPED in step 1 -> " + e.message)
end

disp(" "); disp("===== 2  LOG IN 23 WAYS, and compare with Sift's Python client =====")
nSameP = 0; nLazy = 0; nRefused = 0; nBad = 0; nLeak = 0; nSkipRule = 0; nSkipOK = 0; msgs = strings(0, 1);
if ready
    for r = 1:size(A, 1)
        try
            k = double(A(r, 1)); cls = A(r, 8);
            if k == 0, file = fullfile(work, "no_such_file.toml"); else, file = fullfile(work, "f" + k + ".toml"); end
            [st, key, uri, ks, us, opened, msg] = sift_t104_login(char(A(r, 3)), char(A(r, 4)), char(A(r, 2)), char(A(r, 5)), char(A(r, 6)), char(A(r, 7)), char(file));
            st = string(st); ks = string(ks); us = string(us); msg = replace(string(msg), string(work), "<temp>");
            if isempty(key), key = ""; else, key = string(key); end
            if isempty(uri), uri = ""; else, uri = string(uri); end
            if contains(msg, "FAKE-"), nLeak = nLeak + 1; end
            asExpected = st == A(r, 9) && key == A(r, 10) && uri == A(r, 11) && ks == A(r, 12) && us == A(r, 13) && (st ~= "ok" || opened == (A(r, 14) == "1"));
            explicit = strlength(A(r, 2)) > 0;
            haveBoth = (strlength(A(r, 3)) > 0 && strlength(A(r, 4)) > 0) || (~explicit && (strlength(A(r, 3)) > 0 || strlength(A(r, 5)) > 0) && (strlength(A(r, 4)) > 0 || strlength(A(r, 6)) > 0));
            if haveBoth, nSkipRule = nSkipRule + 1; nSkipOK = nSkipOK + (st == "ok" && ~opened); end
            if st == "ok"
                yn = "no"; if opened, yn = "yes"; end
                got = "key from " + ks + ", address from " + us + ", file opened: " + yn;
            else
                got = "error"; msgs(end + 1) = A(r, 15) + " -> " + msg; %#ok<SAGROW>
            end
            if ~asExpected
                verdict = "MISMATCH"; nBad = nBad + 1; got = got + " | key " + key + " | address " + uri;
            elseif cls == "same"
                verdict = "SAME AS PYTHON"; nSameP = nSameP + 1;
            elseif cls == "lazy"
                verdict = "WORKS WITHOUT OPENING THE FILE (Python stops)"; nLazy = nLazy + 1;
            else
                verdict = "REFUSED AS DESIGNED (Python reads it)"; nRefused = nRefused + 1;
            end
            disp(r + ". " + A(r, 15)); disp("      Python client: " + A(r, 16) + " | this login: " + got + " | " + verdict)
        catch e
            nBad = nBad + 1; disp("row " + r + " STOPPED -> " + e.message)
        end
    end
else
    disp("skipped.")
end

disp(" "); disp("===== 3  THE ERROR MESSAGES AN ENGINEER WOULD SEE =====")
for k = 1:numel(msgs), disp(msgs(k)); end

disp(" "); disp("===== 4  TOTALS =====")
disp("same as the Python client: " + nSameP + " | works without opening the file where Python stops: " + nLazy + " | refused as designed: " + nRefused + " | MISMATCH: " + nBad)
disp("cases where options or the environment supplied both values: " + nSkipRule + " | file left unopened in: " + nSkipOK)
disp("error messages that show a key: " + nLeak)
disp("LOGIN ORDER BEHAVES AS DESIGNED, NEVER OPENS THE FILE WHEN IT HAS BOTH VALUES, AND NEVER SHOWS A KEY: " + string(ready && nBad == 0 && nLeak == 0 && nSkipRule == nSkipOK))

disp(" "); disp("===== 5  CLEAN UP =====")
try
    if onPath, rmpath(work); end
    clear sift_t104_login
    if isfolder(work), rmdir(work, 's'); end
    disp("temporary folder still there: " + string(isfolder(work)))
catch e
    disp("could not clean up -> " + e.message + " | folder: " + work)
end
disp(" "); disp("Done.")

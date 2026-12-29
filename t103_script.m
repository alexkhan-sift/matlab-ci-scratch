clearvars
disp("MATLAB " + version)
q = string(char(34)); nl = string(newline); crlf = string(char([13 10]));
U = "https://api.example.com"; S = "https://staging.example.com"; G = "grpc-api.example.com:443";
work = fullfile(tempdir, "sift_t103"); ready = false; onPath = false;
top = "grpc_uri = " + q + G + q + nl + "rest_uri = " + q + U + q + nl + "app_uri = " + q + "https://app.example.com" + q + nl + "api_key = " + q + "FAKE-KEY-TOP" + q + nl;
stg = nl + "[staging]" + nl + "grpc_uri = " + q + G + q + nl + "rest_uri = " + q + S + q + nl + "api_key = " + q + "FAKE-KEY-STG" + q + nl;
labels = ["01 real shape", "02 Windows line endings", "03 with comments", "04 older spelling apikey", "05 empty key at top", "06 staging has no key", "07 old-style default block", "08 single quotes", "09 profile name in quotes", "10 profile on one line", "11 a number setting", "12 triple-quoted key", "13 byte-order mark", "14 saved as UTF-16", "15 closing quote missing"];
T = strings(1, 15);
T(1) = top + stg;
T(2) = replace(top + stg, nl, crlf);
T(3) = "# my Sift settings" + nl + replace(top, q + "FAKE-KEY-TOP" + q, q + "FAKE-KEY-TOP" + q + "  # main key") + nl + "[staging] # test system" + nl + extractAfter(stg, "[staging]" + nl);
T(4) = replace(top, "api_key", "apikey") + stg;
T(5) = replace(top, "FAKE-KEY-TOP", "") + stg;
T(6) = top + replace(stg, "api_key = " + q + "FAKE-KEY-STG" + q + nl, "");
T(7) = "[default]" + nl + "rest_uri = " + q + U + q + nl + "api_key = " + q + "FAKE-KEY-BLOCK" + q + nl + stg;
T(8) = replace(top + stg, q, "'");
T(9) = top + nl + "[" + q + "my profile" + q + "]" + nl + "rest_uri = " + q + S + q + nl + "api_key = " + q + "FAKE-KEY-MP" + q + nl;
T(10) = top + nl + "staging = { rest_uri = " + q + S + q + ", api_key = " + q + "FAKE-KEY-STG" + q + " }" + nl;
T(11) = top + "timeout = 30" + nl + stg;
T(12) = replace(top, q + "FAKE-KEY-TOP" + q, "'''FAKE-KEY-TOP'''") + stg;
T(13) = top + stg;
T(14) = top + stg;
T(15) = "rest_uri = " + q + U + q + nl + "api_key = " + q + "FAKE-SECRET-XYZ" + nl + stg;
wantLen = [251, 260, 296, 250, 239, 226, 189, 251, 217, 218, 264, 255, 254, 504, 179];
wantSum = [2604743, 2701455, 3641356, 2582783, 2379584, 2181846, 1462424, 2614133, 1925195, 1936769, 2873039, 2666904, 2669178, 5231332, 1314886];
% Each row of A: file number, profile asked for, what Sift's Python client does, and the key and address it returns.
% "refuse" marks a valid file that the Python client reads but this small reader is designed to refuse.
A = ["1", "", "ok", "FAKE-KEY-TOP", "https://api.example.com";
    "1", "staging", "ok", "FAKE-KEY-STG", "https://staging.example.com";
    "1", "nosuch", "error", "", "";
    "1", "default", "error", "", "";
    "2", "", "ok", "FAKE-KEY-TOP", "https://api.example.com";
    "2", "staging", "ok", "FAKE-KEY-STG", "https://staging.example.com";
    "3", "", "ok", "FAKE-KEY-TOP", "https://api.example.com";
    "3", "staging", "ok", "FAKE-KEY-STG", "https://staging.example.com";
    "4", "", "ok", "FAKE-KEY-TOP", "https://api.example.com";
    "5", "", "ok", "", "https://api.example.com";
    "6", "staging", "ok", "", "https://staging.example.com";
    "7", "", "ok", "", "";
    "7", "default", "ok", "FAKE-KEY-BLOCK", "https://api.example.com";
    "8", "", "ok", "FAKE-KEY-TOP", "https://api.example.com";
    "8", "staging", "ok", "FAKE-KEY-STG", "https://staging.example.com";
    "9", "my profile", "ok", "FAKE-KEY-MP", "https://staging.example.com";
    "10", "staging", "refuse", "FAKE-KEY-STG", "https://staging.example.com";
    "11", "", "refuse", "FAKE-KEY-TOP", "https://api.example.com";
    "12", "", "refuse", "FAKE-KEY-TOP", "https://api.example.com";
    "13", "", "error", "", "";
    "14", "", "error", "", "";
    "15", "staging", "error", "", "";
    "0", "", "ok", "", ""];
fn = [
"function [status, key, uri, msg] = sift_t103_read(file, profile)"
"status = 'ok'; key = ''; uri = ''; msg = '';"
"try"
"    if ~isfile(file)"
"        if ~isempty(profile), error('sift:credentials', 'Profile ''%s'' was requested, but there is no Sift settings file at %s.', profile, file); end"
"        return"
"    end"
"    fid = fopen(file, 'r'); b = fread(fid, [1 Inf], '*uint8'); fclose(fid);"
"    [heads, tbl, keys, vals] = parseSettings(b, file);"
"    if isempty(profile)"
"        want = 0;"
"    else"
"        want = find(strcmp(heads, profile), 1);"
"        if isempty(want)"
"            if isempty(heads), listed = '(none)'; else, listed = strjoin(heads, ', '); end"
"            error('sift:credentials', 'Profile ''%s'' was not found in %s. Profiles defined there: %s.', profile, file, listed);"
"        end"
"    end"
"    key = pick(tbl, keys, vals, want, {'api_key', 'apikey'});"
"    uri = pick(tbl, keys, vals, want, {'rest_uri'});"
"catch e"
"    status = 'error'; msg = e.message; key = ''; uri = '';"
"end"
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

disp(" "); disp("===== 1  WRITE 15 MADE-UP SETTINGS FILES AND THE READER, and check the files are byte-for-byte the ones Python read =====")
try
    if isfolder(work), rmdir(work, 's'); end
    mkdir(work); nSame = 0;
    for k = 1:15
        if k == 13, b = [uint8([239 187 191]), unicode2native(char(T(k)), 'UTF-8')];
        elseif k == 14, b = [uint8([255 254]), unicode2native(char(T(k)), 'UTF-16LE')];
        else, b = unicode2native(char(T(k)), 'UTF-8'); end
        fid = fopen(fullfile(work, "f" + k + ".toml"), 'w'); fwrite(fid, b); fclose(fid);
        nSame = nSame + (numel(b) == wantLen(k) && mod(sum(double(b) .* (1:numel(b))), 1000000007) == wantSum(k));
    end
    writelines(fn, fullfile(work, "sift_t103_read.m"));
    addpath(work); onPath = true;
    ready = nSame == 15 && exist("sift_t103_read", "file") == 2;
    disp("files identical to the ones Python read: " + nSame + " of 15 | reader in place: " + string(exist("sift_t103_read", "file") == 2))
catch e
    disp("STOPPED in step 1 -> " + e.message)
end

disp(" "); disp("===== 2  READ EACH FILE THE WAY THE SDK WOULD, and compare with Sift's Python client =====")
nSameOK = 0; nSameErr = 0; nRefused = 0; nBad = 0; nLeak = 0; msgs = strings(0, 1);
if ready
    for r = 1:size(A, 1)
        try
            k = double(A(r, 1)); prof = A(r, 2); kind = A(r, 3);
            if k == 0, file = fullfile(work, "no_such_file.toml"); lab = "(no settings file)"; else, file = fullfile(work, "f" + k + ".toml"); lab = labels(k); end
            if strlength(prof) == 0, ask = "default"; else, ask = "profile " + prof; end
            [st, key, uri, msg] = sift_t103_read(char(file), char(prof));
            st = string(st); msg = replace(string(msg), string(work), "<temp>");
            if isempty(key), key = ""; else, key = string(key); end
            if isempty(uri), uri = ""; else, uri = string(uri); end
            if contains(msg, "FAKE-"), nLeak = nLeak + 1; end
            if kind == "ok" && st == "ok" && key == A(r, 4) && uri == A(r, 5)
                verdict = "SAME"; nSameOK = nSameOK + 1; got = "key " + key + " | address " + uri;
                if strlength(key) == 0, got = "no key | address " + uri; end
            elseif kind == "error" && st == "error"
                verdict = "SAME (both refuse)"; nSameErr = nSameErr + 1; got = "error"; msgs(end + 1) = lab + " -> " + msg; %#ok<SAGROW>
            elseif kind == "refuse" && st == "error" && startsWith(msg, "Cannot read")
                verdict = "REFUSED AS DESIGNED (Python reads it)"; nRefused = nRefused + 1; got = "error"; msgs(end + 1) = lab + " -> " + msg; %#ok<SAGROW>
            else
                verdict = "MISMATCH"; nBad = nBad + 1; got = st + " | key " + key + " | address " + uri + " | " + msg;
            end
            disp(pad(lab, 27) + " | " + pad(ask, 18) + " | " + verdict + " | " + got)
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
disp("same answer as the Python client: " + nSameOK + " | both refuse: " + nSameErr + " | refused as designed: " + nRefused + " | MISMATCH: " + nBad)
disp("error messages that show a key: " + nLeak)
disp("READER MATCHES THE PYTHON CLIENT OR REFUSES SAFELY, AND NEVER SHOWS A KEY: " + string(ready && nBad == 0 && nLeak == 0))

disp(" "); disp("===== 5  CLEAN UP =====")
try
    if onPath, rmpath(work); end
    clear sift_t103_read
    if isfolder(work), rmdir(work, 's'); end
    disp("temporary folder still there: " + string(isfolder(work)))
catch e
    disp("could not clean up -> " + e.message + " | folder: " + work)
end
disp(" "); disp("Done.")

% MATLAB SDK TDD review, audit batch C (item O5).
% Reruns eleven MATLAB-only test scripts exactly as logged. No Sift calls, no API key.
% Writes: one output file next to this script, and three temporary .mat files that the scripts delete.
% Clears the variables in the MATLAB workspace before each test, so one test's variables cannot affect the next.
clearvars
batchC_here = string(fileparts(mfilename("fullpath"))); if batchC_here == "", batchC_here = string(pwd); end
batchC_log = fullfile(batchC_here, "batchC_output_R" + version("-release") + ".txt");
if isfile(batchC_log), delete(batchC_log); end
diary(batchC_log)
disp("AUDIT BATCH C on MATLAB " + version + " | started " + string(datetime("now")))

clearvars -except batchC_here batchC_log
disp(" "); disp("################################################################")
disp("##### BATCH C: Test 19, script as logged")
disp("################################################################")
try
% ---- begin Test 19 ----
disp("MATLAB " + version)
t = datetime(2026,7,1,0,0,0, TimeZone="UTC") + seconds(0:3)';
mk = @(vals, name) setRun(timetable(t, vals, VariableNames="Value"), name);
if ~exist("setRun", "file") && ~exist("setRun", "var")
    setRun = @(tt, name) subsasgn(addprop(tt, ["RunName", "RunId"], ["table", "table"]), ...
        substruct(".", "Properties", ".", "CustomProperties", ".", "RunName"), name);
    mk = @(vals, name) setRun(timetable(t, vals, VariableNames="Value"), name);
end
yn = @(x) string(mat2str(x));

disp(" "); disp("===== PART 1: store and display =====")
try
    ttM = mk((1:4)', string(missing)); ttE = mk((1:4)', ""); ttA = mk((11:14)', "dmo_a");
    vM = ttM.Properties.CustomProperties.RunName; vE = ttE.Properties.CustomProperties.RunName;
    fprintf("missing: stored as class %s, size %s, ismissing %s\n", class(vM), mat2str(size(vM)), yn(ismissing(vM)));
    fprintf("empty text: stored as class %s, size %s, ismissing %s, length %d\n", class(vE), mat2str(size(vE)), yn(ismissing(vE)), strlength(vE));
    disp("how the properties display with missing:"); disp(ttM.Properties.CustomProperties)
    disp("how the properties display with empty text:"); disp(ttE.Properties.CustomProperties)
catch e
    disp("PART 1 FAILED -> " + e.message)
end

disp(" "); disp("===== PART 2: comparisons =====")
try
    m = string(missing); e0 = "";
    fprintf("missing == ""dmo_a""      -> %s\n", yn(m == "dmo_a"));
    fprintf("missing == missing      -> %s\n", yn(m == m));
    fprintf("missing ~= ""dmo_a""      -> %s\n", yn(m ~= "dmo_a"));
    fprintf("isequal(missing, missing)  -> %s\n", yn(isequal(m, m)));
    fprintf("isequaln(missing, missing) -> %s\n", yn(isequaln(m, m)));
    fprintf("ismissing(missing)      -> %s\n", yn(ismissing(m)));
    fprintf("empty == ""dmo_a""        -> %s\n", yn(e0 == "dmo_a"));
    fprintf("empty == empty          -> %s\n", yn(e0 == e0));
    fprintf("empty == """"             -> %s\n", yn(e0 == ""));
    fprintf("ismissing(empty)        -> %s\n", yn(ismissing(e0)));
catch e
    disp("PART 2 FAILED -> " + e.message)
end

disp(" "); disp("===== PART 3: does the run name survive common steps? =====")
show = @(label, tt) fprintf("%-34s missing kept: %s\n", label, yn(isprop(tt.Properties.CustomProperties, "RunName") && ismissing(tt.Properties.CustomProperties.RunName)));
showE = @(label, tt) fprintf("%-34s empty kept:   %s\n", label, yn(isprop(tt.Properties.CustomProperties, "RunName") && ~ismissing(tt.Properties.CustomProperties.RunName) && tt.Properties.CustomProperties.RunName == ""));
steps = {
    "pick rows 1 to 2",        @(tt) tt(1:2, :);
    "average per 2 seconds",   @(tt) retime(tt, "regular", "mean", TimeStep=seconds(2));
    "add a column",            @(tt) addvars(tt, tt.Value * 2, NewVariableNames="Twice")};
for s = 1:size(steps, 1)
    try, show(steps{s, 1}, steps{s, 2}(ttM)); catch e, disp(steps{s, 1} + " (missing) FAILED -> " + e.message), end
    try, showE(steps{s, 1}, steps{s, 2}(ttE)); catch e, disp(steps{s, 1} + " (empty) FAILED -> " + e.message), end
end
try
    f = string(tempname) + ".mat"; save(f, "ttM", "ttE"); S = load(f); delete(f);
    show("save to a file and load", S.ttM); showE("save to a file and load", S.ttE);
catch e
    disp("save and load FAILED -> " + e.message)
end
try
    sy = synchronize(ttM, ttA);
    fprintf("line up no-run table with dmo_a:   result has RunName property: %s", yn(isprop(sy.Properties.CustomProperties, "RunName")));
    if isprop(sy.Properties.CustomProperties, "RunName"), fprintf(", value shown as: %s", formattedDisplayText(sy.Properties.CustomProperties.RunName)); end
    fprintf("\n");
catch e
    disp("line up two tables FAILED -> " + e.message)
end
try
    st = [ttA; ttM];
    fprintf("stack dmo_a on top of no-run:      result RunName shown as: %s\n", strtrim(formattedDisplayText(st.Properties.CustomProperties.RunName)));
    st2 = [ttM; ttA];
    fprintf("stack no-run on top of dmo_a:      result RunName shown as: %s\n", strtrim(formattedDisplayText(st2.Properties.CustomProperties.RunName)));
catch e
    disp("stack two tables FAILED -> " + e.message)
end

disp(" "); disp("===== PART 4: pick the no-run table out of a list =====")
try
    listM = {ttA, ttM, mk((21:24)', "dmo_b")}; listE = {ttA, ttE, mk((21:24)', "dmo_b")};
    namesM = cellfun(@(x) x.Properties.CustomProperties.RunName, listM);
    namesE = cellfun(@(x) x.Properties.CustomProperties.RunName, listE);
    fprintf("run names with missing:    %s\n", strtrim(formattedDisplayText(namesM)));
    fprintf("run names with empty text: %s\n", strtrim(formattedDisplayText(namesE)));
    fprintf("find dmo_a (missing list):       %s\n", yn(namesM == "dmo_a"));
    fprintf("find no-run with ismissing:      %s\n", yn(ismissing(namesM)));
    fprintf("find no-run with == missing:     %s\n", yn(namesM == string(missing)));
    fprintf("find dmo_a (empty list):         %s\n", yn(namesE == "dmo_a"));
    fprintf("find no-run with == """":          %s\n", yn(namesE == ""));
    fprintf("unique names (missing list): %s\n", strtrim(formattedDisplayText(unique(namesM))));
catch e
    disp("PART 4 FAILED -> " + e.message)
end

disp(" "); disp("===== PART 5: used in a message =====")
try
    a = "Run: " + string(missing); b = "Run: " + "";
    fprintf("""Run: "" + missing  -> ismissing %s, shown as: %s\n", yn(ismissing(a)), strtrim(formattedDisplayText(a)));
    fprintf("""Run: "" + empty    -> shown as: %s\n", strtrim(formattedDisplayText(b)));
catch e
    disp("PART 5 (joining text) FAILED -> " + e.message)
end
try
    fprintf("fprintf with missing prints: [%s]\n", string(missing));
catch e
    disp("fprintf with missing FAILED -> " + e.message)
end
try
    fprintf("fprintf with empty prints:   [%s]\n", "");
catch e
    disp("fprintf with empty FAILED -> " + e.message)
end
disp(" "); disp("Done.")
% ---- end Test 19 ----
catch batchC_err
    disp("BATCH C: Test 19 STOPPED -> " + batchC_err.message)
end

clearvars -except batchC_here batchC_log
disp(" "); disp("################################################################")
disp("##### BATCH C: Test 20, script as logged")
disp("################################################################")
try
% ---- begin Test 20 ----
disp("MATLAB " + version)
yn = @(x) string(mat2str(x));
t = datetime(2026,7,1,0,0,0, TimeZone="UTC") + seconds(0:3)';
names = ["RunName", "RunId", "HasRun"]; kinds = ["table", "table", "table"];

ttN = timetable(t, (1:4)', VariableNames="Value"); ttN = addprop(ttN, names, kinds);
ttN.Properties.CustomProperties.RunName = ""; ttN.Properties.CustomProperties.RunId = ""; ttN.Properties.CustomProperties.HasRun = false;
ttA = timetable(t, (11:14)', VariableNames="Value"); ttA = addprop(ttA, names, kinds);
ttA.Properties.CustomProperties.RunName = "dmo_a"; ttA.Properties.CustomProperties.RunId = "id-a"; ttA.Properties.CustomProperties.HasRun = true;
ttB = timetable(t, (21:24)', VariableNames="Value"); ttB = addprop(ttB, names, kinds);
ttB.Properties.CustomProperties.RunName = "dmo_b"; ttB.Properties.CustomProperties.RunId = "id-b"; ttB.Properties.CustomProperties.HasRun = true;

disp(" "); disp("===== PART 1: store and display =====")
try
    h = ttN.Properties.CustomProperties.HasRun;
    fprintf("HasRun stored as class %s, size %s, value %s\n", class(h), mat2str(size(h)), yn(h));
    disp("no-run table's properties:"); disp(ttN.Properties.CustomProperties)
    disp("dmo_a table's properties:"); disp(ttA.Properties.CustomProperties)
catch e
    disp("PART 1 FAILED -> " + e.message)
end

disp(" "); disp("===== PART 2: does HasRun survive common steps? =====")
kept = @(tt) yn(isprop(tt.Properties.CustomProperties, "HasRun") && islogical(tt.Properties.CustomProperties.HasRun) && ~tt.Properties.CustomProperties.HasRun);
try, fprintf("pick rows 1 to 2:          kept as false: %s\n", kept(ttN(1:2, :))); catch e, disp("pick rows FAILED -> " + e.message), end
try, fprintf("average per 2 seconds:     kept as false: %s\n", kept(retime(ttN, "regular", "mean", TimeStep=seconds(2)))); catch e, disp("average FAILED -> " + e.message), end
try, fprintf("add a column:              kept as false: %s\n", kept(addvars(ttN, ttN.Value * 2, NewVariableNames="Twice"))); catch e, disp("add a column FAILED -> " + e.message), end
try
    f = string(tempname) + ".mat"; save(f, "ttN"); S = load(f); delete(f);
    fprintf("save to a file and load:   kept as false: %s\n", kept(S.ttN));
catch e
    disp("save and load FAILED -> " + e.message)
end

disp(" "); disp("===== PART 3: pick the no-run tables out of a list =====")
try
    list = {ttA, ttN, ttB};
    has = cellfun(@(x) x.Properties.CustomProperties.HasRun, list);
    fprintf("HasRun across the list:        %s (class %s)\n", yn(has), class(has));
    fprintf("tables with no run (~has):     %s\n", yn(~has));
    fprintf("how many have a run (nnz):     %d\n", nnz(has));
    noRun = list(~has);
    fprintf("picked out %d table, its first value is %d\n", numel(noRun), noRun{1}.Value(1));
catch e
    disp("PART 3 FAILED -> " + e.message)
end

disp(" "); disp("===== PART 4: used in an if, a message and fprintf =====")
try
    if ttN.Properties.CustomProperties.HasRun, r1 = "took the has-run branch"; else, r1 = "took the no-run branch"; end
    if ttA.Properties.CustomProperties.HasRun, r2 = "took the has-run branch"; else, r2 = "took the no-run branch"; end
    disp("if on the no-run table: " + r1); disp("if on the dmo_a table:  " + r2);
catch e
    disp("if FAILED -> " + e.message)
end
try, disp("joined into a message:  " + ("Has run: " + ttN.Properties.CustomProperties.HasRun)); catch e, disp("joining FAILED -> " + e.message), end
try, fprintf("fprintf with %%d prints:   [%d]\n", ttN.Properties.CustomProperties.HasRun); catch e, disp("fprintf FAILED -> " + e.message), end
try, fprintf("fprintf with %%s prints:   [%s]\n", string(ttN.Properties.CustomProperties.HasRun)); catch e, disp("fprintf with string FAILED -> " + e.message), end

disp(" "); disp("===== PART 5: stacking and lining up =====")
try
    s1 = [ttA; ttN]; s2 = [ttN; ttA];
    fprintf("stack dmo_a on top of no-run:  HasRun %s, RunName ""%s""\n", yn(s1.Properties.CustomProperties.HasRun), s1.Properties.CustomProperties.RunName);
    fprintf("stack no-run on top of dmo_a:  HasRun %s, RunName ""%s""\n", yn(s2.Properties.CustomProperties.HasRun), s2.Properties.CustomProperties.RunName);
catch e
    disp("stacking FAILED -> " + e.message)
end
try
    sy = synchronize(ttN, ttA);
    fprintf("line up no-run with dmo_a:     HasRun %s, RunName ""%s""\n", yn(sy.Properties.CustomProperties.HasRun), sy.Properties.CustomProperties.RunName);
catch e
    disp("lining up FAILED -> " + e.message)
end

disp(" "); disp("===== PART 6: cost on 15,000 tables (300 channels x 50 runs, 100 rows each) =====")
try
    nCh = 300; nR = 50; rows = 100;
    tt0 = datetime(2026,4,1,0,0,0, TimeZone="UTC") + seconds(0:rows-1)'; v0 = (1:rows)';
    tic
    D3 = cell(nCh, nR);
    for c = 1:nCh
        for r = 1:nR
            x = timetable(tt0, v0, VariableNames="Value");
            x = addprop(x, ["RunName", "RunId", "ChannelId"], ["table", "table", "table"]);
            x.Properties.CustomProperties.RunName = "dmo_" + r;
            x.Properties.CustomProperties.RunId = "id-" + r;
            x.Properties.CustomProperties.ChannelId = "ch-" + c;
            D3{c, r} = x;
        end
    end
    sec3 = toc; w = whos("D3"); mb3 = w.bytes / 1e6;
    tic
    D4 = cell(nCh, nR);
    for c = 1:nCh
        for r = 1:nR
            x = timetable(tt0, v0, VariableNames="Value");
            x = addprop(x, ["RunName", "RunId", "ChannelId", "HasRun"], ["table", "table", "table", "table"]);
            x.Properties.CustomProperties.RunName = "dmo_" + r;
            x.Properties.CustomProperties.RunId = "id-" + r;
            x.Properties.CustomProperties.ChannelId = "ch-" + c;
            x.Properties.CustomProperties.HasRun = true;
            D4{c, r} = x;
        end
    end
    sec4 = toc; w = whos("D4"); mb4 = w.bytes / 1e6;
    fprintf("without HasRun (3 properties): build %6.2f s, memory %7.1f MB\n", sec3, mb3);
    fprintf("with HasRun    (4 properties): build %6.2f s, memory %7.1f MB\n", sec4, mb4);
    fprintf("extra for HasRun:              %+6.2f s, %+7.1f MB, %.3f ms and %.0f bytes per table\n", sec4 - sec3, mb4 - mb3, 1000 * (sec4 - sec3) / (nCh * nR), 1e6 * (mb4 - mb3) / (nCh * nR));
    clear D3 D4
catch e
    disp("PART 6 FAILED -> " + e.message)
end
disp(" "); disp("Done.")
% ---- end Test 20 ----
catch batchC_err
    disp("BATCH C: Test 20 STOPPED -> " + batchC_err.message)
end

clearvars -except batchC_here batchC_log
disp(" "); disp("################################################################")
disp("##### BATCH C: Test 23, script as logged")
disp("################################################################")
try
% ---- begin Test 23 ----
disp("MATLAB " + version)
yn = @(x) string(mat2str(x));
t0 = datetime(2026,9,1,0,0,0, TimeZone="UTC", Format="yyyy-MM-dd HH:mm:ss.SSS");
chan = "demo_midpage"; run = "demo_midrun";
clean = {struct("t", t0 + seconds([0; 1]), "v", [1; 2]), struct("t", t0 + seconds([2; 3]), "v", [3; 4])};
dirty = {struct("t", t0 + seconds([0; 1]), "v", [1; 2]), struct("t", t0 + seconds([1; 2; 3]), "v", [22; 33; 4])};
sets = {"PART 1: clean pages, no repeat", clean; "PART 2: the same timestamp on two pages (00:00:01 = 2, then 22)", dirty};
kept = struct();

for s = 1:2
    disp(" "); disp("===== " + sets{s, 1} + " =====")
    pages = sets{s, 2};
    T = []; V = [];
    for p = 1:numel(pages), T = [T; pages{p}.t]; V = [V; pages{p}.v]; end %#ok<AGROW>
    [Ts, order] = sort(T); Vs = V(order);
    isRepeat = [false; seconds(diff(Ts)) == 0];
    fprintf("readings received: %d, repeated timestamps found: %d\n", numel(Ts), nnz(isRepeat));

    disp("--- Option A: stop with an error ---")
    try
        if any(isRepeat)
            first = find(isRepeat, 1);
            error("sift:getData:repeatedTimestamp", "Sift returned the same timestamp more than once for channel '%s' in run '%s'. First repeat: %s (values %g and %g). No data was returned. Read the run again, and contact Sift support if this keeps happening.", chan, run, string(Ts(first)), Vs(first - 1), Vs(first));
        end
        ttA = timetable(Ts, Vs, VariableNames="Value");
        fprintf("returned a table: %d rows, each time once: %s\n", height(ttA), yn(issorted(ttA.Properties.RowTimes, "strictascend")));
    catch e
        disp("error identifier: " + e.identifier)
        disp("error message:    " + e.message)
    end

    disp("--- Option B: keep the later value, say nothing ---")
    try
        keep = [~isRepeat(2:end); true];
        ttB = timetable(Ts(keep), Vs(keep), VariableNames="Value");
        fprintf("returned a table: %d rows, each time once: %s\n", height(ttB), yn(issorted(ttB.Properties.RowTimes, "strictascend")));
        disp(ttB)
    catch e
        disp("OPTION B FAILED -> " + e.message)
    end

    disp("--- Option C: keep both rows and warn ---")
    try
        lastwarn("");
        if any(isRepeat)
            warning("sift:getData:repeatedTimestamp", "Sift returned the same timestamp more than once for channel '%s' in run '%s' (%d repeated). Both rows were kept.", chan, run, nnz(isRepeat));
        end
        [wmsg, wid] = lastwarn;
        ttC = timetable(Ts, Vs, VariableNames="Value");
        fprintf("returned a table: %d rows, each time once: %s, warning shown: %s\n", height(ttC), yn(issorted(ttC.Properties.RowTimes, "strictascend")), yn(strlength(string(wmsg)) > 0));
        if strlength(string(wid)) > 0, disp("warning identifier: " + string(wid)), end
        disp(ttC)
        if s == 2, kept.ttB = ttB; kept.ttC = ttC; end
    catch e
        disp("OPTION C FAILED -> " + e.message)
    end
end

disp(" "); disp("===== PART 3: what happens next if the repeat is kept (option C) =====")
try
    rB = retime(kept.ttB, "secondly", "mean"); rC = retime(kept.ttC, "secondly", "mean");
    fprintf("average per second at 00:00:01, option B table: %g\n", rB.Value(2));
    fprintf("average per second at 00:00:01, option C table: %g  (2 and 22 blended)\n", rC.Value(2));
    fprintf("evenly spaced (isregular): option B %s, option C %s\n", yn(isregular(kept.ttB)), yn(isregular(kept.ttC)));
catch e
    disp("PART 3 (averaging) FAILED -> " + e.message)
end
try
    other = timetable(t0 + seconds((0:3)'), (100:103)', VariableNames="Other");
    sy = synchronize(kept.ttC, other);
    fprintf("line up option C table with another channel: %d rows (4 distinct times)\n", height(sy));
catch e
    disp("line up option C table FAILED -> " + e.message)
end

disp(" "); disp("===== PART 4: cost of checking 1,000,000 readings =====")
try
    N = 1000000; Tbig = t0 + milliseconds((0:N-1)');
    tic; inOrder = issorted(Tbig, "strictascend"); secFast = toc;
    tic; [Tsb, ~] = sort(Tbig); nRep = nnz(seconds(diff(Tsb)) == 0); secFull = toc;
    fprintf("quick check (already in order, each time once): %s, %.3f s\n", yn(inOrder), secFast);
    fprintf("full check (sort, then count repeats): %d repeats, %.3f s\n", nRep, secFull);
catch e
    disp("PART 4 FAILED -> " + e.message)
end
disp(" "); disp("Done.")
% ---- end Test 23 ----
catch batchC_err
    disp("BATCH C: Test 23 STOPPED -> " + batchC_err.message)
end

clearvars -except batchC_here batchC_log
disp(" "); disp("################################################################")
disp("##### BATCH C: Test 27, script as logged")
disp("################################################################")
try
% ---- begin Test 27 ----
disp("MATLAB " + version)
d = dictionary("demo_overlap", 1);
d("demo_overlap") = 2;
fprintf("entries after adding the same name twice: %d, value kept: %d\n", numEntries(d), d("demo_overlap"));
% ---- end Test 27 ----
catch batchC_err
    disp("BATCH C: Test 27 STOPPED -> " + batchC_err.message)
end

clearvars -except batchC_here batchC_log
disp(" "); disp("################################################################")
disp("##### BATCH C: Test 28, script as logged")
disp("################################################################")
try
% ---- begin Test 28 ----
disp("MATLAB " + version)
yn = @(x) string(mat2str(x));
t = datetime(2026,7,1,0,0,0, TimeZone="UTC") + seconds(0:3)';
mkT = @(v) timetable(t, v, VariableNames="Value");
tA = mkT((1:4)'); tB = mkT((101:104)'); tN = mkT((201:204)');

disp(" "); disp("===== PART 1: text key from channel ID and run ID =====")
try
    key = @(ch, run) string(ch) + "|" + string(run);
    d = configureDictionary("string", "cell");
    d(key("ch-1", "run-a")) = {tA}; d(key("ch-1", "run-b")) = {tB}; d(key("ch-1", "")) = {tN};
    fprintf("entries: %d (expected 3)\n", numEntries(d));
    x = d(key("ch-1", "run-b")); fprintf("look up ch-1 in run-b: first value %d (expected 101)\n", x{1}.Value(1));
    x = d(key("ch-1", "")); fprintf("look up ch-1 with no run: first value %d (expected 201)\n", x{1}.Value(1));
    fprintf("isKey for a run that is not there: %s\n", yn(isKey(d, key("ch-1", "run-z"))));
    k = keys(d); mine = k(startsWith(k, "ch-1|"));
    fprintf("all keys for ch-1: %s\n", strjoin(mine, "   "));
    try
        y = d(key("ch-1", "run-z")); disp("looking up a missing key returned something, class " + class(y));
    catch e
        disp("looking up a missing key -> ERROR: " + e.message)
    end
catch e
    disp("PART 1 FAILED -> " + e.message)
end

disp(" "); disp("===== PART 2: text key from names, when a name contains the bar =====")
try
    k1 = "motor|temp" + "|" + "run1"; k2 = "motor" + "|" + "temp|run1";
    fprintf("channel 'motor|temp' in run 'run1' gives key: %s\n", k1);
    fprintf("channel 'motor' in run 'temp|run1' gives key: %s\n", k2);
    fprintf("the two different pairs give the same key: %s\n", yn(k1 == k2));
catch e
    disp("PART 2 FAILED -> " + e.message)
end

disp(" "); disp("===== PART 3: a record with two fields as the key =====")
try
    ds = dictionary(struct("channel", "ch-1", "run", "run-a"), {tA});
    ds(struct("channel", "ch-1", "run", "run-b")) = {tB};
    ds(struct("channel", "ch-1", "run", "")) = {tN};
    fprintf("entries: %d (expected 3)\n", numEntries(ds));
    x = ds(struct("channel", "ch-1", "run", "run-b")); fprintf("look up ch-1 in run-b: first value %d (expected 101)\n", x{1}.Value(1));
    fprintf("isKey with the fields in the other order: %s\n", yn(isKey(ds, struct("run", "run-b", "channel", "ch-1"))));
catch e
    disp("PART 3 FAILED -> " + e.message)
end

disp(" "); disp("===== PART 4: a pair of texts as one key =====")
try
    dc = dictionary({["ch-1", "run-a"]}, {tA});
    dc({["ch-1", "run-b"]}) = {tB};
    fprintf("entries: %d (expected 2)\n", numEntries(dc));
    x = dc({["ch-1", "run-b"]}); fprintf("look up ch-1 in run-b: first value %d (expected 101)\n", x{1}.Value(1));
catch e
    disp("PART 4 FAILED -> " + e.message)
end

disp(" "); disp("===== PART 5: a lookup inside a lookup (channel, then run) =====")
try
    inner = configureDictionary("string", "cell");
    inner("run-a") = {tA}; inner("run-b") = {tB}; inner("") = {tN};
    outer = configureDictionary("string", "cell");
    outer("ch-1") = {inner};
    a = outer("ch-1"); b = a{1}("run-b");
    fprintf("look up ch-1, then run-b: first value %d (expected 101)\n", b{1}.Value(1));
    fprintf("runs held for ch-1: %s\n", strjoin("[" + keys(a{1}) + "]", " "));
    disp("steps an engineer writes to reach one table: a = outer(""ch-1""); b = a{1}(""run-b""); tt = b{1};")
catch e
    disp("PART 5 FAILED -> " + e.message)
end

disp(" "); disp("===== PART 6: 'no run' as part of the key =====")
try
    de = configureDictionary("string", "cell"); de("") = {tN};
    fprintf("empty text as a key: stored %d entry, isKey %s\n", numEntries(de), yn(isKey(de, "")));
catch e
    disp("empty text as a key FAILED -> " + e.message)
end
try
    dm = configureDictionary("string", "cell"); dm(string(missing)) = {tN};
    fprintf("missing as a key: stored %d entry, isKey %s\n", numEntries(dm), yn(isKey(dm, string(missing))));
catch e
    disp("missing as a key FAILED -> " + e.message)
end

disp(" "); disp("===== PART 7: the order keys come back in =====")
try
    do = configureDictionary("string", "double");
    for n = ["zebra", "apple", "mango", "banana"], do(n) = strlength(n); end
    fprintf("added in this order: zebra, apple, mango, banana\n");
    fprintf("keys came back as:   %s\n", strjoin(keys(do), ", "));
catch e
    disp("PART 7 FAILED -> " + e.message)
end

disp(" "); disp("===== PART 8: speed at 15,000 timetables (300 channels x 50 runs) =====")
try
    nCh = 300; nR = 50; N = nCh * nR; tt0 = mkT((1:4)');
    chIds = repelem("ch-" + (1:nCh)', nR); runIds = repmat("run-" + (1:nR)', nCh, 1);
    pick = randperm(N, 1000);

    tic; L = cell(N, 1); for i = 1:N, L{i} = tt0; end; secListBuild = toc;
    tic; for i = pick, j = find(chIds == chIds(i) & runIds == runIds(i), 1); x = L{j}; end; secListFind = toc;

    tic; D = configureDictionary("string", "cell"); for i = 1:N, D(chIds(i) + "|" + runIds(i)) = {tt0}; end; secDictBuild = toc;
    tic; for i = pick, x = D(chIds(i) + "|" + runIds(i)); x = x{1}; end; secDictFind = toc;

    fprintf("list:   build %.2f s, 1,000 look-ups by channel and run %.3f s\n", secListBuild, secListFind);
    fprintf("lookup: build %.2f s, 1,000 look-ups by channel and run %.3f s\n", secDictBuild, secDictFind);
    wL = whos("L"); wD = whos("D");
    fprintf("memory reported: list %.1f MB, lookup %.1f MB\n", wL.bytes / 1e6, wD.bytes / 1e6);
catch e
    disp("PART 8 FAILED -> " + e.message)
end
disp(" "); disp("Done.")
% ---- end Test 28 ----
catch batchC_err
    disp("BATCH C: Test 28 STOPPED -> " + batchC_err.message)
end

clearvars -except batchC_here batchC_log
disp(" "); disp("################################################################")
disp("##### BATCH C: Test 32, script as logged")
disp("################################################################")
try
% ---- begin Test 32 ----
disp("MATLAB " + version)
rng(1)
t0 = datetime(2026,3,1,0,0,0, TimeZone="UTC");
specs = {
    "A zeta  r-bbb 02:00",   2, "r-bbb", "zeta",  true
    "B alpha r-aaa 00:00",   0, "r-aaa", "alpha", true
    "C alpha r-ccc 00:00",   0, "r-ccc", "alpha", true
    "D no run      00:00",   0, "",      "",      false
    "E beta  r-ddd empty", NaN, "r-ddd", "beta",  true};
n = size(specs, 1); tts = cell(n, 1);
for i = 1:n
    if isnan(specs{i,2})
        tm = t0 + hours(zeros(0,1)); v = zeros(0,1);
    else
        tm = t0 + hours(specs{i,2}) + seconds((0:2)'); v = (1:3)';
    end
    tt = timetable(tm, v, 'VariableNames', {'Value'});
    tt = addprop(tt, {'RunId','RunName','HasRun','Label'}, {'table','table','table','table'});
    tt.Properties.CustomProperties.Label = specs{i,1};
    tt.Properties.CustomProperties.RunId = specs{i,3};
    tt.Properties.CustomProperties.RunName = specs{i,4};
    tt.Properties.CustomProperties.HasRun = specs{i,5};
    tts{i} = tt;
end
disp("built " + n + " timetables; rows in each: " + mat2str(cellfun(@height, tts)'))

catc = @(x) vertcat(x{:});
firstTimes = @(c) catc(cellfun(@(x) min([x.Properties.RowTimes; NaT(1,1,"TimeZone","UTC")]), c, "UniformOutput", false));
prop = @(c, p) catc(cellfun(@(x) x.Properties.CustomProperties.(p), c, "UniformOutput", false));

disp(" "); disp("===== PART 1  the keys each rule sorts on =====")
disp(table(prop(tts,"Label"), firstTimes(tts), prop(tts,"HasRun"), prop(tts,"RunId"), prop(tts,"RunName"), 'VariableNames', {'Label','FirstTime','HasRun','RunId','RunName'}))

disp("===== PART 2  200 shuffled arrival orders per rule =====")
rules = ["as received", "first reading time only", "run name only", "run ID only", "first time, then no-run last, then run ID", "run name, then run ID"];
for o = 1:numel(rules)
    outcomes = strings(0, 1);
    try
        for trial = 1:200
            c = tts(randperm(n));
            ft = firstTimes(c); id = prop(c, "RunId"); nm = prop(c, "RunName"); noRun = ~prop(c, "HasRun");
            switch o
                case 1, idx = (1:n)';
                case 2, [~, idx] = sortrows(table(ft));
                case 3, [~, idx] = sortrows(table(nm));
                case 4, [~, idx] = sortrows(table(id));
                case 5, [~, idx] = sortrows(table(ft, noRun, id));
                case 6, [~, idx] = sortrows(table(nm, id));
            end
            lab = prop(c(idx), "Label");
            outcomes(end+1, 1) = strjoin(extractBefore(lab, 2), " "); %#ok<SAGROW>
        end
        u = unique(outcomes);
        fprintf("%-44s different results: %d\n", rules(o), numel(u));
        for k = 1:min(numel(u), 3), fprintf("        %s\n", u(k)); end
        if numel(u) > 3, fprintf("        ... and %d more\n", numel(u) - 3); end
    catch e
        fprintf("%-44s FAILED -> %s\n", rules(o), e.message);
    end
end

disp(" "); disp("===== PART 3  time to order 15,000 timetables =====")
try
    N = 15000; big = cell(N, 1);
    t1 = tic;
    for i = 1:N
        tt = tts{1 + mod(i, n)};
        tt.Properties.CustomProperties.RunId = "r-" + string(randi(1e9));
        big{i} = tt;
    end
    fprintf("built %d timetables in %.2f s\n", N, toc(t1));
    t1 = tic; ft = firstTimes(big); id = prop(big, "RunId"); noRun = ~prop(big, "HasRun"); tKeys = toc(t1);
    t1 = tic; [~, idx] = sortrows(table(ft, noRun, id)); tSort = toc(t1);
    fprintf("read the keys: %.3f s; sort: %.3f s; first three in order: %s\n", tKeys, tSort, strjoin(prop(big(idx(1:3)), "RunId"), ", "));
    t1 = tic; [~, idx2] = sortrows(table(id)); tSort2 = toc(t1);
    fprintf("sort by run ID only: %.3f s\n", tSort2);
catch e
    disp("PART 3 FAILED -> " + e.message)
end
disp(" "); disp("Done.")
% ---- end Test 32 ----
catch batchC_err
    disp("BATCH C: Test 32 STOPPED -> " + batchC_err.message)
end

clearvars -except batchC_here batchC_log
disp(" "); disp("################################################################")
disp("##### BATCH C: Test 42, script as logged")
disp("################################################################")
try
% ---- begin Test 42 ----
disp("MATLAB " + version)
t0 = datetime(2026,12,1,0,0,0, TimeZone="UTC");
specs = {
    "ch000001", "demo_multi", "as000001", "sample_one_demo_asset",   "rn000001", "demo_multi_run_1", [1;2;3]
    "ch000002", "demo_multi", "as000002", "sample_one_demo_asset_2", "rn000002", "demo_multi_run_2", [101;102;103]};
withAsset = {'ChannelId','ChannelName','AssetId','AssetName','RunId','RunName','HasRun'};
noAsset = {'ChannelId','ChannelName','RunId','RunName','HasRun'};
catc = @(x) vertcat(x{:});
prop = @(c, p) catc(cellfun(@(x) x.Properties.CustomProperties.(p), c, "UniformOutput", false));
list = cell(2, 1);
for i = 1:2
    tt = timetable(t0 + seconds((0:2)'), specs{i,7}, 'VariableNames', {'Value'});
    tt = addprop(tt, withAsset, repmat({'table'}, 1, numel(withAsset)));
    tt.Properties.CustomProperties.ChannelId = specs{i,1};
    tt.Properties.CustomProperties.ChannelName = specs{i,2};
    tt.Properties.CustomProperties.AssetId = specs{i,3};
    tt.Properties.CustomProperties.AssetName = specs{i,4};
    tt.Properties.CustomProperties.RunId = specs{i,5};
    tt.Properties.CustomProperties.RunName = specs{i,6};
    tt.Properties.CustomProperties.HasRun = true;
    list{i} = tt;
end

disp(" "); disp("===== PART 1  what one timetable stores =====")
disp(list{2}.Properties.CustomProperties)

disp("===== PART 2  are the asset properties kept =====")
a = list{2}; want = a.Properties.CustomProperties.AssetName;
ops = ["pick rows", "average with retime", "add a column", "save and load"];
for o = 1:4
    try
        switch o
            case 1, b = a(1:2, :);
            case 2, b = retime(a, 'regular', 'mean', 'TimeStep', seconds(2));
            case 3, b = addvars(a, [7;8;9], 'NewVariableNames', {'Extra'});
            case 4, f = [tempname '.mat']; save(f, 'a'); S = load(f); delete(f); b = S.a;
        end
        got = b.Properties.CustomProperties.AssetName;
        fprintf("%-22s AssetName %s | AssetId %s | kept: %s\n", ops(o), got, b.Properties.CustomProperties.AssetId, string(isequal(got, want)));
    catch e
        fprintf("%-22s FAILED -> %s\n", ops(o), e.message);
    end
end

disp(" "); disp("===== PART 3  pick one of two same-named channels by asset =====")
try
    disp("channel names: " + strjoin(prop(list, "ChannelName"), ", "))
    disp("asset names:   " + strjoin(prop(list, "AssetName"), ", "))
    hit = prop(list, "AssetName") == "sample_one_demo_asset_2";
    disp("matches for sample_one_demo_asset_2: " + nnz(hit) + " | values: " + mat2str(list{hit}.Value'))
catch e
    disp("FAILED -> " + e.message)
end

disp(" "); disp("===== PART 4  combine the two =====")
try
    first = list{1}; second = list{2};
    s = synchronize(first, second);
    disp("side by side (synchronize): columns " + strjoin(string(s.Properties.VariableNames), ", ") + " | AssetName kept: " + s.Properties.CustomProperties.AssetName)
catch e
    disp("synchronize FAILED -> " + e.message)
end
try
    v = [list{1}; list{2}];
    disp("stacked: rows " + height(v) + " | AssetName kept: " + v.Properties.CustomProperties.AssetName + " | times strictly increasing: " + string(issorted(v.Properties.RowTimes, 'strictascend')))
catch e
    disp("stacking FAILED -> " + e.message)
end

disp(" "); disp("===== PART 5  cost on 15,000 timetables =====")
try
    N = 15000; labels = ["without the asset properties", "with the asset properties"]; sets = {noAsset, withAsset};
    for k = 1:2
        base = timetable(t0 + seconds((0:2)'), [1;2;3], 'VariableNames', {'Value'});
        base = addprop(base, sets{k}, repmat({'table'}, 1, numel(sets{k})));
        for p = string(sets{k}), base.Properties.CustomProperties.(p) = "some text value"; end
        base.Properties.CustomProperties.HasRun = true;
        big = cell(N, 1); t1 = tic;
        for i = 1:N
            tt = base; tt.Properties.CustomProperties.RunId = "r-" + i; big{i} = tt;
        end
        secs = toc(t1); w = whos('big');
        fprintf("%-30s build %.2f s | memory %.1f MB\n", labels(k), secs, w.bytes / 1e6);
    end
catch e
    disp("PART 5 FAILED -> " + e.message)
end
disp(" "); disp("Done.")
% ---- end Test 42 ----
catch batchC_err
    disp("BATCH C: Test 42 STOPPED -> " + batchC_err.message)
end

clearvars -except batchC_here batchC_log
disp(" "); disp("################################################################")
disp("##### BATCH C: Test 44, script as logged")
disp("################################################################")
try
% ---- begin Test 44 ----
disp("MATLAB " + version)
msg = "getData needs a Run or a StartTime. With neither, it would fetch every reading the channel has, from every run.";
stopsWhen = @(hasRun, hasStart) ~(hasRun || hasStart);
outcome = ["fetches", "STOPS with the error"];

disp(" "); disp("===== PART 1  which calls would stop =====")
nStops = 0;
for hasRun = [true false]
    for hasStart = [true false]
        for hasEnd = [true false]
            s = stopsWhen(hasRun, hasStart); nStops = nStops + s;
            fprintf("Run given: %-5s | StartTime given: %-5s | EndTime given: %-5s -> %s\n", string(hasRun), string(hasStart), string(hasEnd), outcome(s + 1));
        end
    end
end
disp("combinations that stop: " + nStops + " of 8")

disp(" "); disp("===== PART 2  raise the error and catch it =====")
try
    error("sift:invalidRequest", "%s", msg);
catch e
    disp("class: " + class(e))
    disp("identifier: " + e.identifier)
    disp("starts with sift: -> " + string(startsWith(e.identifier, "sift:")))
    disp("message: " + e.message)
end

disp(" "); disp("===== PART 3  what the engineer sees if they don't catch it =====")
disp(getReport(e, "basic"))

disp(" "); disp("===== PART 4  catch this error by ID, let others through =====")
try
    error("sift:invalidRequest", "%s", msg);
catch e
    if e.identifier == "sift:invalidRequest", disp("this error: caught by its ID"); else, rethrow(e); end
end
try
    try
        error("sift:auth", "Sift rejected the API key.");
    catch e2
        if e2.identifier == "sift:invalidRequest", disp("WRONG: a different error was caught"); else, rethrow(e2); end
    end
catch e3
    disp("a different error passed through untouched: " + e3.identifier)
end
disp(" "); disp("Done.")
% ---- end Test 44 ----
catch batchC_err
    disp("BATCH C: Test 44 STOPPED -> " + batchC_err.message)
end

clearvars -except batchC_here batchC_log
disp(" "); disp("################################################################")
disp("##### BATCH C: Test 45, step 3, script as logged")
disp("################################################################")
try
% ---- begin Test 45, step 3 ----
disp("MATLAB " + version)
nums = @(x) strjoin(compose("%.0f", double(x)), ", ");
u = uint32([2147483648 4294967295 0 1 2147483647]);
want = [-2147483648 -1 0 1 2147483647];

disp(" "); disp("===== PART 1  a signed enum's numbers, three ways =====")
fprintf("    %-26s %s\n", "as uint32:", nums(u));
fprintf("    %-26s %s\n", "int32(u):", nums(int32(u)));
fprintf("    %-26s %s\n", "typecast(u, 'int32'):", nums(typecast(u, 'int32')));
disp("    int32(u) is right:             " + string(isequal(double(int32(u)), want)))
disp("    typecast(u, 'int32') is right: " + string(isequal(double(typecast(u, 'int32')), want)))
disp("    type after typecast: " + class(typecast(u, 'int32')))

disp(" "); disp("===== PART 2  the number-to-name list, converted the same way =====")
listKeys = u; listNames = ["MIN", "MINUS_1", "ZERO", "ONE", "MAX"];
v = typecast(uint32([4294967295 1 0 2147483648 4294967295]), 'int32');
[found, idx] = ismember(v, typecast(listKeys, 'int32'));
disp("    readings: " + nums(v))
disp("    names with the list converted too: " + strjoin(listNames(idx(found)), ", ") + " | found " + nnz(found) + " of " + numel(v))
try
    found2 = ismember(v, listKeys);
    disp("    with the list left as uint32: found " + nnz(found2) + " of " + numel(v))
catch e
    disp("    with the list left as uint32: MATLAB stopped -> " + e.message)
end

disp(" "); disp("===== PART 3  an unsigned enum is left alone =====")
plain = uint32([0 1 2 3]);
disp("    stays uint32: " + class(plain) + " | values " + nums(plain))

disp(" "); disp("===== PART 4  1,000,000 values: speed and round trip =====")
big = uint32(randi([0 4294967295], 1, 1e6));
tic; s = typecast(big, 'int32'); t = toc;
fprintf("    typecast took %.4f s | negatives %d | back to uint32 gives the same numbers: %s\n", t, nnz(s < 0), string(isequal(typecast(s, 'uint32'), big)));

disp(" "); disp("===== PART 5  in a timetable =====")
tt = timetable(datetime(2026, 12, 6, 0, 0, (0:4)', 'TimeZone', 'UTC'), typecast(u, 'int32')', 'VariableNames', "demo_enum_channel");
part = tt(2:3, :);
disp("    column type: " + class(tt.demo_enum_channel) + " | after picking rows: " + class(part.demo_enum_channel) + " | values " + nums(tt.demo_enum_channel))
disp(" "); disp("Done.")
% ---- end Test 45, step 3 ----
catch batchC_err
    disp("BATCH C: Test 45, step 3 STOPPED -> " + batchC_err.message)
end

clearvars -except batchC_here batchC_log
disp(" "); disp("################################################################")
disp("##### BATCH C: Test 46, script as logged")
disp("################################################################")
try
% ---- begin Test 46 ----
disp("MATLAB " + version)
fix = @(s) fillmissing(s, 'constant', "<undefined>");
show = @(label, x) fprintf("    %-34s %s\n", label, strjoin(fix(string(x)), ", "));
first = @(a) a(1);
toNames = @(v, keys, names) categorical(string(arrayfun(@(x) first([names(keys == x), "UNKNOWN (" + string(x) + ")"]), v, 'UniformOutput', false)));

disp(" "); disp("===== PART 1  unsigned enum, every value has a name =====")
keys = uint32([0 1 2]); names = ["IDLE", "ARMED", "FIRING"]; v = uint32([0 1 2 1]);
show("numbers:", v); show("built-in categorical:", categorical(v, keys, names)); show("helper:", toNames(v, keys, names));

disp(" "); disp("===== PART 2  unsigned enum, one value (7) has no name =====")
v = uint32([0 7 1]);
show("numbers:", v); show("built-in categorical:", categorical(v, keys, names)); show("helper:", toNames(v, keys, names));
disp("    built-in: how many show as undefined: " + nnz(isundefined(categorical(v, keys, names))))

disp(" "); disp("===== PART 3  signed enum, with a value (-5) that has no name =====")
keysU = uint32([4294967295 0 1]); names = ["MINUS_1", "ZERO", "ONE"];
keys = typecast(keysU, 'int32'); v = typecast(uint32([4294967295 4294967291 0 1]), 'int32');
show("numbers:", v); show("built-in categorical:", categorical(v, keys, names)); show("helper:", toNames(v, keys, names));

disp(" "); disp("===== PART 4  signed readings against a name list left unconverted =====")
try
    show("built-in categorical:", categorical(v, keysU, names));
catch e
    disp("    built-in: MATLAB stopped -> " + e.message)
end
try
    show("helper:", toNames(v, keysU, names));
catch e
    disp("    helper: MATLAB stopped -> " + e.message)
end

disp(" "); disp("===== PART 5  in a timetable, and the numbers kept =====")
tt = timetable(datetime(2026, 12, 6, 0, 0, (0:3)', 'TimeZone', 'UTC'), v', 'VariableNames', "demo_mode");
tt2 = tt; tt2.demo_mode = toNames(tt.demo_mode, keys, names);
disp("    column type before: " + class(tt.demo_mode) + " | after the helper: " + class(tt2.demo_mode))
show("after the helper:", tt2.demo_mode');
disp("    the original numbers are still in the first timetable: " + string(isequal(tt.demo_mode', v)))

disp(" "); disp("===== PART 6  1,000,000 values: speed =====")
big = int32(randi([-1 1], 1, 1e6));
tic; c1 = categorical(big, keys, names); t1 = toc;
tic; [tf, idx] = ismember(big, keys); out = strings(size(big)); out(tf) = names(idx(tf)); out(~tf) = "UNKNOWN (" + string(big(~tf)) + ")"; c2 = categorical(out); t2 = toc;
fprintf("    built-in %.3f s | helper done in bulk %.3f s | same names: %s\n", t1, t2, string(isequal(string(c1), string(c2))));
disp(" "); disp("Done.")
% ---- end Test 46 ----
catch batchC_err
    disp("BATCH C: Test 46 STOPPED -> " + batchC_err.message)
end

clearvars -except batchC_here batchC_log
disp(" "); disp("################################################################")
disp("##### BATCH C: Test 12, script as logged")
disp("################################################################")
try
% ---- begin Test 12 ----
disp("MATLAB " + version)
mb = @(name) evalin("base", "getfield(whos('" + name + "'), 'bytes')") / 1e6;

disp(" "); disp("===== PART 1: about 1,000,000 rows across 3 runs =====")
try
    nRuns = 3; n = 333334;
    t = datetime(2026,4,1,0,0,0, TimeZone="UTC") + milliseconds(0:n-1)';
    vals = arrayfun(@(k) k * 1e6 + (1:n)', 1:nRuns, "UniformOutput", false);
    runNames = "dmo_" + (1:nRuns);
    T = repmat(t, nRuns, 1); V = vertcat(vals{:});

    tic
    A = timetable(T, V, categorical(repelem(runNames', n)), VariableNames=["Value", "Run"]);
    A = sortrows(A);
    secA = toc;

    tic
    A2 = timetable(T, V, repelem(runNames', n), VariableNames=["Value", "Run"]);
    A2 = sortrows(A2);
    secA2 = toc;

    tic
    B = cell(1, nRuns);
    for k = 1:nRuns
        tt = timetable(t, vals{k}, VariableNames="Value");
        tt = addprop(tt, ["RunName", "RunId"], ["table", "table"]);
        tt.Properties.CustomProperties.RunName = runNames(k);
        tt.Properties.CustomProperties.RunId = "id-" + k;
        B{k} = tt;
    end
    secB = toc;

    fprintf("rows in total: %d\n", height(A));
    fprintf("%-46s build %6.2f s   memory %7.1f MB\n", "A  one table, Run column stored as category", secA, mb("A"));
    fprintf("%-46s build %6.2f s   memory %7.1f MB\n", "A2 one table, Run column stored as text", secA2, mb("A2"));
    fprintf("%-46s build %6.2f s   memory %7.1f MB\n", "B  three tables, run kept in properties", secB, mb("B"));

    disp("--- everyday use ---")
    tic; x = A(A.Run == "dmo_2", :); s1 = toc;
    tic; y = B{2}; s2 = toc;
    fprintf("get one run's data:          A %.3f s (%d rows)   B %.3f s (%d rows)\n", s1, height(x), s2, height(y));

    tic; rb = retime(B{2}, "secondly", "mean"); s3 = toc;
    tic; ra = retime(x(:, "Value"), "secondly", "mean"); s4 = toc;
    fprintf("average one run per second:  A %.3f s after the split (%d rows)   B %.3f s (%d rows)\n", s4, height(ra), s3, height(rb));
    try
        tic; rall = retime(A(:, "Value"), "secondly", "mean"); s5 = toc;
        fprintf("average A without splitting: %.3f s, %d rows, first value %.1f (this mixes the three runs)\n", s5, height(rall), rall.Value(1));
    catch e
        disp("average A without splitting: ERROR -> " + e.message)
    end
    try
        tic; sy = synchronize(B{1}, B{2}); s6 = toc;
        fprintf("line two runs up (B):        %.3f s, %d rows, %d columns\n", s6, height(sy), width(sy));
    catch e
        disp("line two runs up (B): ERROR -> " + e.message)
    end
    fprintf("times strictly increasing:   A %d   B %d\n", issorted(A.Properties.RowTimes, "strictascend"), issorted(B{1}.Properties.RowTimes, "strictascend"));
    fprintf("evenly spaced (isregular):   A %d   B %d\n", isregular(A), isregular(B{1}));
catch e
    disp("PART 1 FAILED -> " + e.message)
end

disp(" "); disp("===== PART 2: 300 channels across 50 runs, 100 rows each =====")
try
    nCh = 300; nR = 50; rows = 100;
    tt0 = datetime(2026,4,1,0,0,0, TimeZone="UTC") + seconds(0:rows-1)';
    v0 = (1:rows)';

    tic
    C = cell(nCh, nR);
    for c = 1:nCh
        for r = 1:nR
            C{c, r} = timetable(tt0, v0, VariableNames="Value");
        end
    end
    secPlain = toc;

    tic
    D = cell(nCh, nR);
    for c = 1:nCh
        for r = 1:nR
            x = timetable(tt0, v0, VariableNames="Value");
            x = addprop(x, ["RunName", "RunId", "ChannelId"], ["table", "table", "table"]);
            x.Properties.CustomProperties.RunName = "dmo_" + r;
            x.Properties.CustomProperties.RunId = "id-" + r;
            x.Properties.CustomProperties.ChannelId = "ch-" + c;
            D{c, r} = x;
        end
    end
    secProps = toc;

    tic
    E = cell(nCh, 1);
    Tall = repmat(tt0, nR, 1); Vall = repmat(v0, nR, 1);
    Rall = categorical(repelem("dmo_" + (1:nR)', rows));
    for c = 1:nCh
        x = timetable(Tall, Vall, Rall, VariableNames=["Value", "Run"]);
        x = sortrows(x);
        x = addprop(x, "ChannelId", "table");
        x.Properties.CustomProperties.ChannelId = "ch-" + c;
        E{c} = x;
    end
    secE = toc;

    fprintf("%-58s build %6.2f s   memory %7.1f MB\n", "B  15,000 tables, no properties", secPlain, mb("C"));
    fprintf("%-58s build %6.2f s   memory %7.1f MB\n", "B  15,000 tables, with run and channel properties", secProps, mb("D"));
    fprintf("%-58s build %6.2f s   memory %7.1f MB\n", "A  300 tables of 5,000 rows, Run column, sorted", secE, mb("E"));
    fprintf("per table: B with properties %.2f ms   A %.2f ms\n", 1000 * secProps / (nCh * nR), 1000 * secE / nCh);
catch e
    disp("PART 2 FAILED -> " + e.message)
end
disp(" "); disp("Done.")
% ---- end Test 12 ----
catch batchC_err
    disp("BATCH C: Test 12 STOPPED -> " + batchC_err.message)
end

disp(" "); disp("AUDIT BATCH C finished " + string(datetime("now")))
diary off
disp("Output saved to: " + batchC_log)

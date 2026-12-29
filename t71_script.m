clearvars
disp("MATLAB " + version)
try
    t0 = datetime(2026, 10, 13, 0, 0, 0, "TimeZone", "UTC");
    listOf = @(s) "[" + string(sprintf('%s; ', fillmissing(reshape(string(s), 1, []), "constant", "(blank)"))) + "]";
    % made-up channels, each the way getData would return it: one timetable with a column named Value
    pNames = ["rpm", "count", "flag", "mode", "big", "raw", "late", "small"];
    pTimes = {[0 1 2 3], [0 2 4], [1 3 5], [0 5], [0 3], 2, [2 3], [0 3]};
    pVals = {[1500.5 1510.25 1490 1505]', int32([10 0 30])', [true false true]', ["IDLE" "RUN"]', [int64(9007199254740992) + 1; int64(5)], {uint8([1 2])}, [3.5 4.5]', [int64(7); int64(8)]};
    pUnits = ["rpm", "count", "", "", "", "", "V", ""];
    pool = cell(1, 8);
    for k = 1:8
        Tk = timetable(t0 + seconds(pTimes{k})', pVals{k}, 'VariableNames', {'Value'});
        Tk.Properties.VariableUnits = {char(pUnits(k))};
        Tk = addprop(Tk, {'ChannelName', 'ChannelId'}, {'variable', 'variable'});
        Tk.Properties.CustomProperties.ChannelName = "full.name.of." + pNames(k); Tk.Properties.CustomProperties.ChannelId = "id-" + pNames(k);
        pool{k} = Tk;
        disp("   " + pNames(k) + ": " + class(Tk.Value) + ", readings at seconds " + listOf(pTimes{k}))
    end
    before = pool;
    % each case: what it is, which channels, the column names the engineer picks, the Fill option ("" means none given)
    cases = {"1  decimal + text, no Fill given", [1 4], ["rpm" "mode"], "";
             "2  decimal + whole number + true-or-false, no Fill given", [1 2 3], ["rpm" "count" "flag"], "";
             "3  the same three, Fill=""previous"" (hold the last reading)", [1 2 3], ["rpm" "count" "flag"], "previous";
             "4  the same three, Fill=""double"" (turn into decimals, blank in gaps)", [1 2 3], ["rpm" "count" "flag"], "double";
             "5  decimal + a whole number too large to be exact as a decimal, Fill=""double""", [1 5], ["rpm" "big"], "double";
             "6  decimal + a small int64, Fill=""double""", [1 8], ["rpm" "small"], "double";
             "7  decimal + bytes", [1 6], ["rpm" "raw"], "";
             "8  two channels given the same column name", [1 7], ["x" "x"], "";
             "9  a decimal channel that starts late + whole number, Fill=""previous""", [7 2], ["late" "count"], "previous";
             "10 a column name longer than this release allows", [1 4], [string(repmat('n', 1, 70)) "mode"], ""};
    for c = 1:size(cases, 1)
        disp(" "); disp("----- case " + cases{c, 1} + " -----")
        tts = pool(cases{c, 2}); names = cases{c, 3}; fillOpt = cases{c, 4}; lastwarn('');
        try
            % ===== the prototype of sift.combine starts here =====
            if numel(unique(names)) ~= numel(names), error("sift:combine:names", "Each column needs its own name. Names given: %s", strjoin(names, ", ")); end
            tooLong = names(strlength(names) > namelengthmax);
            if ~isempty(tooLong), error("sift:combine:names", "A column name is longer than this MATLAB release allows (%d characters): %d characters.", namelengthmax, strlength(tooLong(1))); end
            isBytes = cellfun(@(T) iscell(T.Value), tts); needsChoice = cellfun(@(T) isinteger(T.Value) || islogical(T.Value), tts);
            if any(isBytes), error("sift:combine:bytes", "Bytes channels cannot be combined: %s. Use each from its own timetable.", strjoin(names(isBytes), ", ")); end
            if any(needsChoice) && fillOpt == "", error("sift:combine:fillNeeded", "These channels are whole-number or true-or-false and have no blank value: %s. Choose Fill=""previous"" to hold the last reading, or Fill=""double"" to turn them into decimals with blanks.", strjoin(names(needsChoice), ", ")); end
            for k = 1:numel(tts)
                T = renamevars(tts{k}, "Value", names(k));
                if fillOpt == "double" && needsChoice(k)
                    v = T.(names(k)); d = double(v);
                    if ~islogical(v) && ~all(cast(d, class(v)) == v), error("sift:combine:notExact", "Channel %s holds a whole number too large to be exact as a decimal. Use Fill=""previous"", or use this channel from its own timetable.", names(k)); end
                    T.(names(k)) = d;
                end
                tts{k} = T;
            end
            leftOut = 0;
            if fillOpt == "previous"
                S = synchronize(tts{:}, "union", "previous");
                firstsC = cellfun(@(T) T.Properties.RowTimes(1), tts(needsChoice), 'UniformOutput', false); firsts = vertcat(firstsC{:});
                if ~isempty(firsts), startAt = max(firsts); leftOut = nnz(S.Properties.RowTimes < startAt); S = S(S.Properties.RowTimes >= startAt, :); end
                if leftOut > 0, warning("sift:combine:rowsLeftOut", "%d rows before %s were left out, because a whole-number or true-or-false channel had no reading yet to hold.", leftOut, string(startAt)); end
            else
                S = synchronize(tts{:});
            end
            % ===== the prototype ends here =====
            disp("RESULT: a table of " + height(S) + " rows | columns " + listOf(S.Properties.VariableNames) + " | types " + listOf(varfun(@class, S, "OutputFormat", "cell")))
            disp(S)
            [wMsg, wId] = lastwarn; if wId ~= "", disp("WARNING GIVEN: " + string(wId) + " | " + string(wMsg)); end
            out = strings(1, 3);
            try, out(1) = listOf(S.Properties.VariableUnits); catch, out(1) = "LOST"; end
            try, out(2) = listOf(S.Properties.CustomProperties.ChannelName); catch, out(2) = "LOST"; end
            try, out(3) = listOf(S.Properties.CustomProperties.ChannelId); catch, out(3) = "LOST"; end
            disp("DETAILS KEPT -> units " + out(1) + " | ChannelName " + out(2) + " | ChannelId " + out(3))
        catch eC
            disp("STOPPED WITH AN ERROR: " + string(eC.identifier) + " | " + string(eC.message))
        end
    end
    disp(" "); disp("THE TABLES PASSED IN WERE NOT CHANGED: " + string(isequal(pool, before)))
catch e
    disp("TEST STOPPED -> " + e.message)
end
disp(" "); disp("Done. Nothing was sent to Sift.")

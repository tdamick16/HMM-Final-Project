function csvToStockMat(csvFilePath, outputMatPath)
    % csvToStockMat Converts a stock CSV file into the .mat format required by the HMM model.
    if nargin < 2
        [folder, name, ~] = fileparts(csvFilePath);
        outputMatPath = fullfile(folder, name + ".mat");
    end

    % Read CSV and preserve original column names
    opts = detectImportOptions(csvFilePath);
    opts.VariableNamingRule = 'preserve';

    % Read Date column as raw text so readtable doesn't turn it into NaT
    dateColIdx = find(strcmpi(opts.VariableNames, 'Date'), 1);
    if isempty(dateColIdx)
        error('CSV must contain a Date column.');
    end
    opts = setvartype(opts, opts.VariableNames{dateColIdx}, 'string');

    T = readtable(csvFilePath, opts);

    % Helper to find columns case-insensitively
    colNames = T.Properties.VariableNames;
    getCol = @(target) T.(colNames{strcmpi(colNames, target)});

    % Helper to convert price columns to double (handles "$" or "," if present)
    toPrice = @(col) str2double(erase(string(col), ["$", ",", " "]));

    try
        rawDate = strtrim(getCol('Date'));
        Open    = toPrice(getCol('Open'));
        Close   = toPrice(getCol('Close'));
        High    = toPrice(getCol('High'));
        Low     = toPrice(getCol('Low'));
    catch
        error('CSV must contain Date, Open, Close, High, and Low columns.');
    end

    % Try common date formats, rejecting literal 00xx years from 2-digit year strings
    Date = NaT(size(rawDate));
    formats = ["MM/dd/yyyy", "MM/dd/yy", "yyyy-MM-dd", "dd/MM/yyyy", "dd/MM/yy"];
    for fmt = formats
        try
            parsed = datetime(rawDate, 'InputFormat', fmt, 'PivotYear', 1950);
            validDates = parsed(~isnat(parsed));
            if ~isempty(validDates) && all(year(validDates) >= 1900)
                Date = parsed;
                break;
            end
        catch
        end
    end

    % Final fallback: let MATLAB auto-detect (handles timestamps, month names, etc.)
    if all(isnat(Date))
        try
            Date = datetime(rawDate);
        catch
            error('Could not parse Date column. First raw value is: "%s"', rawDate(1));
        end
    end

    Date.Format = 'yyyy-MM-dd';

    % Force column vectors
    Date  = Date(:);
    Open  = Open(:);
    Close = Close(:);
    High  = High(:);
    Low   = Low(:);

    % Remove missing rows and sort chronologically
    cleanTable = table(Date, Open, Close, High, Low);
    cleanTable = rmmissing(cleanTable);
    cleanTable = sortrows(cleanTable, 'Date', 'ascend');

    % Unpack and save
    Date  = cleanTable.Date;
    Open  = cleanTable.Open;
    Close = cleanTable.Close;
    High  = cleanTable.High;
    Low   = cleanTable.Low;

    save(outputMatPath, 'Date', 'Open', 'Close', 'High', 'Low');
    fprintf('Saved %d trading days to %s\n', height(cleanTable), outputMatPath);
end
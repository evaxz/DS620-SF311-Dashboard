// Power Query (M) for table FactRequests, exported from SF311_2024-2025.pbix
// Parameter DataFolder = folder that holds vw6y-z8j6.csv, ending with a backslash

let
    // SF 311 Cases (data.sfgov.org, vw6y-z8j6), requests 1 Jan 2024 - 31 Dec 2025
    Source   = Csv.Document(File.Contents(DataFolder & "vw6y-z8j6.csv"),
                 [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Renamed  = Table.RenameColumns(Promoted, {
                 {"service_request_id","RequestID"}, {"requested_datetime","OpenedDT"}, {"closed_date","ClosedDT"},
                 {"status_description","Status"}, {"agency_responsible","AgencyRaw"}, {"service_name","RequestType"},
                 {"service_subtype","Subtype"}, {"supervisor_district","DistrictRaw"},
                 {"analysis_neighborhood","Neighborhood"}, {"source","Channel"}}, MissingField.Ignore),
    NoTest   = Table.SelectRows(Renamed, each [Channel] <> "Test"),
    Typed    = Table.TransformColumns(NoTest, {
                 {"OpenedDT", each try DateTime.FromText(_, [Culture="en-US"]) otherwise null, type datetime},
                 {"ClosedDT", each if _ = null or _ = "" then null else try DateTime.FromText(_, [Culture="en-US"]) otherwise null, type nullable datetime},
                 {"Neighborhood", each if _ = null or Text.Trim(_) = "" then "No neighborhood" else Text.Trim(_), type text},
                 {"RequestType", each Text.Trim(_ ?? ""), type text},
                 {"Subtype", each Text.Trim(_ ?? ""), type text}}),
    AddDate  = Table.AddColumn(Typed, "Received", each DateTime.Date([OpenedDT]), type date),
    AddDist  = Table.AddColumn(AddDate, "District", each
                 let d = try Number.Round(Number.FromText([DistrictRaw], "en-US")) otherwise null
                 in if d = null or d < 1 or d > 11 then "No district" else "District " & Text.From(d), type text),
    AddAgency= Table.AddColumn(AddDist, "Agency", each
                 let a = Text.Upper([AgencyRaw] ?? "") in
                 if Text.StartsWith(a, "PW") or Text.StartsWith(a, "DPW") then "Public Works"
                 else if Text.StartsWith(a, "MTA") or Text.Contains(a, "PARKING ENFORCEMENT") then "SFMTA"
                 else if Text.StartsWith(a, "RECOLOGY") then "Recology"
                 else if Text.Contains(a, "HEALTHY STREETS") or Text.Contains(a, "HSOC") then "Healthy Streets Ops"
                 else if Text.StartsWith(a, "311") then "311"
                 else if Text.Contains(a, "RPD") or Text.Contains(a, "REC AND PARK") or Text.Contains(a, "RECREATION") then "Rec & Park"
                 else if Text.StartsWith(a, "PUC") then "PUC"
                 else "Other", type text),
    AddKey   = Table.AddColumn(AddAgency, "TypeKey", each [RequestType] & " | " & [Subtype], type text),
    AddHours = Table.AddColumn(AddKey, "HoursToComplete", each
                 if [ClosedDT] = null then null else Duration.TotalHours([ClosedDT] - [OpenedDT]), type nullable number),
    AddFlag  = Table.AddColumn(AddHours, "QualityFlag", each
                 if [ClosedDT] = null then "Open"
                 else if [HoursToComplete] < 0 then "Invalid"
                 else if [HoursToComplete] < 1/60 then "Instant"
                 else if [HoursToComplete] > 8760 then "Extreme"
                 else "Valid", type text),
    Slim     = Table.SelectColumns(AddFlag, {"RequestID","Received","Status","Agency","RequestType","Subtype","TypeKey",
                 "District","Neighborhood","Channel","HoursToComplete","QualityFlag"}),
    Timed    = Table.SelectRows(Slim, each [QualityFlag] = "Valid" or [QualityFlag] = "Extreme"),
    Bench    = Table.SelectRows(Table.Group(Timed, {"TypeKey"}, {
                 {"TypeMedianHours", each List.Median([HoursToComplete]), type number},
                 {"TypeTimedN", each Table.RowCount(_), Int64.Type}}), each [TypeTimedN] >= 200),
    Merged   = Table.NestedJoin(Slim, {"TypeKey"}, Bench, {"TypeKey"}, "B", JoinKind.LeftOuter),
    Expanded = Table.ExpandTableColumn(Merged, "B", {"TypeMedianHours"}),
    Beats    = Table.AddColumn(Expanded, "BeatsTypeMedian", each
                 if [TypeMedianHours] = null or not List.Contains({"Valid","Extreme"}, [QualityFlag]) then null
                 else if [HoursToComplete] < [TypeMedianHours] then 1
                 else if [HoursToComplete] = [TypeMedianHours] then 0.5
                 else 0, type nullable number),
    AddTrend = Table.AddColumn(Beats, "InTrendAnalysis", each true, type logical),
    Final    = Table.RemoveColumns(AddTrend, {"TypeMedianHours"})
in
    Final

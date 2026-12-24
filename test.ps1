# Tests every endpoint. Start the server first (start.cmd), then run this in a second terminal.
$base = 'http://localhost:8080/BookTrainWebServiceRest/resources/trains'
$script:failed = 0
$script:results = @()

# Sends a request and returns its status, content type and body, for error statuses too.
function Send($method, $url, $form) {
    $options = @{ Method = $method; Uri = $url; UseBasicParsing = $true }
    if ($form) { $options.Body = $form; $options.ContentType = 'application/x-www-form-urlencoded' }
    try {
        $r = Invoke-WebRequest @options
        $body = ''
        if ($r.RawContentStream) { $body = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray()) }
        return @{ Status = [int]$r.StatusCode; Type = "$($r.Headers['Content-Type'])"; Body = $body }
    } catch {
        if (-not $_.Exception.Response) { throw }
        return @{ Status = [int]$_.Exception.Response.StatusCode; Type = ''; Body = '' }
    }
}

# $check receives the response and must return $true.
function Test($name, $method, $url, $form, $status, $check) {
    $r = Send $method $url $form
    $ok = $r.Status -eq $status
    if ($ok -and $check) { try { $ok = [bool](& $check $r) } catch { $ok = $false } }
    if (-not $ok) { $script:failed++ }
    $script:results += New-Object PSObject -Property @{
        Result = $(if ($ok) { 'PASS' } else { 'FAIL' }); Status = $r.Status; Expected = $status; Test = $name }
    Write-Host "`n$method $url" -ForegroundColor Cyan
    if ($form) { Write-Host "form: $(($form.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join '&')" }
    Write-Host "HTTP $($r.Status)  $($r.Type)"
    if ($r.Body) { Write-Host $r.Body }
    return $r
}
function IsXml($r) { $r.Type -like 'application/xml*' }
function Count($r, $path) { ([xml]$r.Body).SelectNodes($path).Count }

try { $null = Send 'GET' $base } catch {
    Write-Host "The server does not answer on $base. Run start.cmd first." -ForegroundColor Red
    exit 1
}

$null = Test 'List all trains' GET $base $null 200 { param($r) (IsXml $r) -and (Count $r '/trains/train') -eq 3 }
$null = Test 'Train TR123' GET "$base/numTrain-TR123" $null 200 { param($r) (IsXml $r) -and ([xml]$r.Body).train.numTrain -eq 'TR123' }
$null = Test 'Unknown train' GET "$base/numTrain-XXX" $null 204
$null = Test 'Search (URL from the TP)' GET "$base/search?departure=poitiers&arrival=paris&arrivalhour=1250" $null 200 {
    param($r) (IsXml $r) -and (Count $r '/trains/train') -eq 1 -and ([xml]$r.Body).trains.train.numTrain -eq 'TR123' }
$null = Test 'Search by cities only' GET "$base/search?departure=poitiers&arrival=paris" $null 200 { param($r) (Count $r '/trains/train') -eq 3 }
$null = Test 'Search with no match' GET "$base/search?departure=lyon" $null 200 { param($r) (IsXml $r) -and (Count $r '/trains') -eq 1 -and (Count $r '/trains/train') -eq 0 }
$null = Test 'Search with a bad hour' GET "$base/search?arrivalhour=abc" $null 400

$books = "$base/booktrains"
$before = Count (Send 'GET' $books) '/booktrains/booktrain'
$created = Test 'Create a reservation' POST $books @{ numTrain = 'TR127'; numberPlaces = 2 } 200 { param($r) $r.Body -match '^\d+$' }
$id = $created.Body
$null = Test 'Create for an unknown train' POST $books @{ numTrain = 'XXX'; numberPlaces = 2 } 204
$null = Test 'Create with 0 places' POST $books @{ numTrain = 'TR127'; numberPlaces = 0 } 400
$null = Test 'List all reservations' GET $books $null 200 { param($r) (IsXml $r) -and (Count $r '/booktrains/booktrain') -eq ($before + 1) }
$null = Test 'Reservation by number' GET "$books/$id" $null 200 {
    param($r) $b = ([xml]$r.Body).booktrain; (IsXml $r) -and $b.bookNumber -eq $id -and $b.currentTrain.numTrain -eq 'TR127' -and $b.numberPlaces -eq '2' }
$null = Test 'Modify a reservation' PUT "$books/$id" @{ numberPlaces = 5 } 200 { param($r) ([xml]$r.Body).booktrain.numberPlaces -eq '5' }
$null = Test 'Change was saved' GET "$books/$id" $null 200 { param($r) ([xml]$r.Body).booktrain.numberPlaces -eq '5' }
$null = Test 'Delete a reservation' DELETE "$books/$id" $null 202
$null = Test 'Deleted one is gone' GET "$books/$id" $null 204
$null = Test 'Delete it again' DELETE "$books/$id" $null 204
$null = Test 'List after delete' GET $books $null 200 { param($r) (IsXml $r) -and (Count $r '/booktrains/booktrain') -eq $before }

Write-Host "`nResult  Expected  Actual  Test"
foreach ($t in $script:results) {
    Write-Host ('{0,-6}  {1,-8}  {2,-6}  {3}' -f $t.Result, $t.Expected, $t.Status, $t.Test)
}
Write-Host "$($script:results.Count - $script:failed) of $($script:results.Count) tests passed."
exit $script:failed

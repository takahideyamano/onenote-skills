#requires -Version 5.1
# Local OneNote desktop automation, using the 2013 XML schema. No calls to cloud APIs.
# https://learn.microsoft.com/office/client-developer/onenote/application-interface-onenote
# https://learn.microsoft.com/office/client-developer/onenote/enumerations-onenote-developer-reference
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$Request, [switch]$AllowWrite)
Set-StrictMode -Version 2
$ErrorActionPreference = 'Stop'
$ns = 'http://schemas.microsoft.com/office/onenote/2013/onenote'
$invariant = [Globalization.CultureInfo]::InvariantCulture
$state = [ordered]@{ok=$false; action=''; mayHaveWritten=$false}
function Stop-Bridge([string]$code) { $script:state.error=$code; throw $code }

function Get-Field([string]$key, [int]$limit = 1024) {
    $prop = $req.PSObject.Properties[$key]
    if (!$prop -or $prop.Value -isnot [string] -or [string]::IsNullOrWhiteSpace($prop.Value) -or $prop.Value.Length -gt $limit) { Stop-Bridge "INVALID_$key" }
    $s = $prop.Value
    if ($key -ne 'text' -and ($s -ne $s.Trim() -or $s -match '[\x00-\x1f]')) { Stop-Bridge "INVALID_$key" }
    return [xml.xmlconvert]::VerifyXmlChars($s)
}

function Read-SafeXml([string]$raw) {
    if (!$raw -or $raw -match '<!DOCTYPE') { Stop-Bridge 'EMPTY_OR_UNSAFE_XML' }
    $doc = New-Object System.Xml.XmlDocument
    $doc.XmlResolver=$null
    $doc.LoadXml($raw)
    if ($doc.DocumentElement.NamespaceURI -ne $ns) { Stop-Bridge 'SCHEMA_MISMATCH' }
    return $doc
}

function Get-Tree([string]$id, [int]$scope) {
    [string]$xml=''
    $null=$app.GetHierarchy($id,$scope,[ref]$xml,2)
    return Read-SafeXml $xml
}

function Confirm-Node($node) {
    if (!$node -or !$node.GetAttribute('ID')) { Stop-Bridge 'INVALID_TARGET' }
    foreach ($e in $node.SelectNodes('ancestor-or-self::*')) {
        foreach ($attr in @('isRecycleBin','isInRecycleBin','isDeleted','isLocked','isConflictPage')) {
            if ($e.GetAttribute($attr) -in @('true','1')) { Stop-Bridge 'INACCESSIBLE_OR_CONFLICT' }
        }
        if ($writing -and $e.GetAttribute('readOnly') -in @('true','1')) { Stop-Bridge 'READ_ONLY' }
    }
}

function Get-Unique($tree, [string]$tag, [string]$attr, [string]$value) {
    $found = @($tree.GetElementsByTagName($tag,$ns) | Where-Object { $_.GetAttribute($attr) -ceq $value })
    if ($found.Count -ne 1) { Stop-Bridge ("EXPECTED_ONE_" + $tag.ToUpperInvariant() + "_FOUND_" + $found.Count) }
    Confirm-Node $found[0]
    return $found[0]
}

function Get-PageTree {
    $hier = Get-Tree $bookId 3
    $null = Get-Unique $hier Notebook ID $bookId
    $selected = Get-Unique $hier Section ID $sectionId
    $parent = $selected.SelectSingleNode("ancestor::*[local-name()='Notebook'][1]")
    if (!$parent -or $parent.GetAttribute('ID') -cne $bookId) { Stop-Bridge 'WRONG_NOTEBOOK' }
    $pages = Get-Tree $sectionId 4
    $null = Get-Unique $pages Section ID $sectionId
    return $pages
}

function Confirm-Page($tree,[string]$id) {
    $target = Get-Unique $tree Page ID $id
    if ($target.ParentNode.LocalName -ne 'Section' -or $target.ParentNode.GetAttribute('ID') -cne $sectionId) { Stop-Bridge 'WRONG_SECTION' }
}

function Get-TextLines($container) {
    if (!$container) { return '' }
    $lines = foreach ($node in $container.GetElementsByTagName('T',$ns)) {
        $html = $node.InnerText -replace '(?i)<br\s*/?>',"`n" -replace '<[^>]*>',''
        [Net.WebUtility]::HtmlDecode($html).Replace([char]160,[char]32)
    }
    return ($lines -join "`n")
}

function Read-Page([string]$id) {
    [string]$raw=''
    $null=$app.GetPageContent($id,[ref]$raw,0,2)
    $root = (Read-SafeXml $raw).DocumentElement
    if ($root.LocalName -ne 'Page' -or $root.GetAttribute('ID') -cne $id) { Stop-Bridge 'WRONG_PAGE' }
    Confirm-Node $root
    $rev=$root.GetAttribute('lastModifiedTime')
    if (!$rev) { Stop-Bridge 'NO_REVISION' }
    $titleText=Get-TextLines ($root.SelectSingleNode("*[local-name()='Title']"))
    $body = foreach ($outline in $root.SelectNodes("*[local-name()='Outline']")) { Get-TextLines $outline }
    return @{node=$root; revision=$rev; title=$titleText; text=($body -join "`n")}
}

function Get-PageLink([string]$id) {
    [string]$url=''
    $null=$app.GetHyperlinkToObject($id,'',[ref]$url)
    if (!$url -or $url -notmatch '^(onenote:|https://)') { Stop-Bridge 'NO_PAGE_LINK' }
    return $url
}

function Format-Paragraph([string]$value) {
    $safe=[Net.WebUtility]::HtmlEncode($value)
    return "<one:OE><one:T><![CDATA[$safe]]></one:T></one:OE>"
}

function Get-Bottom($node) {
    $top = 100.0
    foreach ($item in $node.SelectNodes("*[local-name()='Outline' or local-name()='Image' or local-name()='InkDrawing' or local-name()='InsertedFile' or local-name()='MediaFile']")) {
        $position=$item.SelectSingleNode("*[local-name()='Position']")
        $size=$item.SelectSingleNode("*[local-name()='Size']")
        if (!$position -or !$size) { Stop-Bridge 'UNKNOWN_PAGE_LAYOUT' }
        $bottom = [double]::Parse($position.GetAttribute('y'),$invariant)+[double]::Parse($size.GetAttribute('height'),$invariant)+18
        if ([double]::IsNaN($bottom) -or [double]::IsInfinity($bottom)) { Stop-Bridge 'UNKNOWN_PAGE_LAYOUT' }
        $top = [Math]::Max($top,$bottom)
    }
    return [Math]::Ceiling($top).ToString($invariant)
}

function Test-Record($page) {
    $lines=$page.text -split "`n"
    $hits=@(for ($i=0; $i -lt $lines.Length; $i++) { if ($lines[$i] -cmatch ('^\d{4}-\d\d-\d\d \[' + [regex]::Escape($key) + '\]$')) { $i } })
    if (!$hits.Count) { return $false }
    if ($hits.Count -ne 1) { Stop-Bridge 'MULTIPLE_RECORDS' }
    $start=$hits[0]+1
    $finish=$start
    while ($finish -lt $lines.Length -and $lines[$finish] -cnotmatch '^\d{4}-\d\d-\d\d \[[A-Za-z0-9._:-]+\]$') { $finish++ }
    if ($finish -eq $start -or ($lines[$start..($finish-1)] -join "`n").TrimEnd() -cne $bodyText.TrimEnd()) { Stop-Bridge 'RECORD_KEY_CONFLICT' }
    return $true
}

function Invoke-Bridge {
    $action=Get-Field action 12
    if ($action -cnotin @('find','list','read','create','append')) { Stop-Bridge 'INVALID_ACTION' }
    $state.action=$action
    $writing=$action -in @('create','append')
    if ($writing -and !$AllowWrite) { Stop-Bridge 'WRITE_GATE_REQUIRED' }
    if ($action -eq 'find') {
        $bookName=Get-Field notebook
        $sectionName=Get-Field section
        $book=Get-Unique (Get-Tree '' 2) Notebook name $bookName
        $bookId=$book.GetAttribute('ID')
        $section=Get-Unique (Get-Tree $bookId 3) Section name $sectionName
        $owner=$section.SelectSingleNode("ancestor::*[local-name()='Notebook'][1]")
        if (!$owner -or $owner.GetAttribute('ID') -cne $bookId) { Stop-Bridge 'WRONG_NOTEBOOK' }
        $state.notebookId=$bookId
        $state.sectionId=$section.GetAttribute('ID')
        return
    }
    $bookId=Get-Field notebookId
    $sectionId=Get-Field sectionId
    $state.notebookId=$bookId
    $state.sectionId=$sectionId
    $tree=Get-PageTree
    $items=@((Get-Unique $tree Section ID $sectionId).SelectNodes("*[local-name()='Page']"))
    if ($action -eq 'list') {
        $state.pages=@(foreach ($item in $items) {
            Confirm-Node $item
            [ordered]@{pageId=$item.GetAttribute('ID'); title=$item.GetAttribute('name')}
        })
        return
    }
    if ($writing) {
        $key=Get-Field recordKey 80
        if ($key -cnotmatch '^[A-Za-z0-9._:-]+$') { Stop-Bridge 'INVALID_RECORD_KEY' }
        $bodyText=(Get-Field text 32000).Replace("`r`n","`n").Replace("`r","`n").Replace([char]160,[char]32)
        if ($bodyText -cmatch '(?m)^\d{4}-\d\d-\d\d \[[A-Za-z0-9._:-]+\]$') { Stop-Bridge 'RESERVED_HEADER' }
    }
    if ($action -eq 'create') {
        $title=Get-Field title 180
        $existing=@($items | Where-Object { $_.GetAttribute('name') -eq $title })
        if ($existing.Count) { Stop-Bridge 'TITLE_ALREADY_EXISTS' }
        [string]$pageId=''
        $state.mayHaveWritten=$true
        try { $null=$app.CreateNewPage($sectionId,[ref]$pageId,1) }
        finally { if ($pageId) { $state.pageId=$pageId } }
        if (!$pageId) { Stop-Bridge 'NO_NEW_PAGE_ID' }
        $state.pageId=$pageId
        Confirm-Page (Get-PageTree) $pageId
    } else {
        $pageId=Get-Field pageId
        Confirm-Page $tree $pageId
        $state.pageId=$pageId
    }
    $page=Read-Page $pageId
    $state.link=Get-PageLink $pageId
    if ($action -eq 'read') {
        $state.text=$page.text
        $state.title=$page.title
        $state.revision=$page.revision
        return
    }
    $titleXml=''
    if ($action -eq 'append') {
        $expected=Get-Field revision 80
        if (Test-Record $page) {
            $state.unchanged=$true
            $state.revision=$page.revision
            return
        }
        if ($expected -cne $page.revision) { Stop-Bridge 'STALE_REVISION' }
    } else {
        if ($page.title.Trim() -or $page.text.Trim()) { Stop-Bridge 'NEW_PAGE_NOT_EMPTY' }
        $titleXml='<one:Title>'+(Format-Paragraph $title)+'</one:Title>'
    }
    $when=[Xml.XmlConvert]::ToDateTime($page.revision,[Xml.XmlDateTimeSerializationMode]::Utc)
    if ($when.ToOADate() -le 0) { Stop-Bridge 'NO_REVISION' }
    $y=Get-Bottom $page.node
    $safeId=[Security.SecurityElement]::Escape($pageId)
    $header=[DateTime]::Now.ToString('yyyy-MM-dd',$invariant)+" [$key]"
    $paragraphs=@(Format-Paragraph $header) + @(foreach ($line in ($bodyText -split "`n")) { Format-Paragraph $line })
    $changes='<one:Page xmlns:one="'+$ns+'" ID="'+$safeId+'">'+$titleXml+'<one:Outline><one:Position x="36" y="'+$y+'"/><one:OEChildren>'+($paragraphs -join '')+'</one:OEChildren></one:Outline></one:Page>'
    Confirm-Page (Get-PageTree) $pageId
    $state.mayHaveWritten=$true
    $null=$app.UpdatePageContent($changes,$when,2,$false)
    Confirm-Page (Get-PageTree) $pageId
    $after=Read-Page $pageId
    if (!(Test-Record $after) -or ($action -eq 'create' -and $after.title -cne $title)) { Stop-Bridge 'VERIFY_FAILED' }
    $state.revision=$after.revision
    $state.unchanged=$false
}
# CLI
$app=$null
try {
    [Console]::OutputEncoding=[Text.UTF8Encoding]::new($false)
    if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') { Stop-Bridge 'STA_REQUIRED' }
    if ($Request -match '^(?:[\\/]{2}|[^:]+::)' -or $Request -match '^[^\\/]{2,}:') { Stop-Bridge 'LOCAL_JSON_REQUIRED' }
    $absolute=$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Request)
    if ($absolute -notmatch '^[A-Za-z]:\\' -or [IO.DriveInfo]::new([IO.Path]::GetPathRoot($absolute)).DriveType -ne 'Fixed') { Stop-Bridge 'LOCAL_JSON_REQUIRED' }
    $file=Get-Item -LiteralPath $absolute -ErrorAction Stop
    if ($file -isnot [IO.FileInfo] -or $file.Length -gt 262144 -or $file.FullName.StartsWith('\\')) { Stop-Bridge 'LOCAL_JSON_REQUIRED' }
    $req=[IO.File]::ReadAllText($file.FullName,[Text.UTF8Encoding]::new($false,$true)) | ConvertFrom-Json
    if ($req -isnot [PSCustomObject]) { Stop-Bridge 'INVALID_REQUEST' }
    $state.action=Get-Field action 12
    if ($state.action -cnotin @('find','list','read','create','append')) { Stop-Bridge 'INVALID_ACTION' }
    if ($state.action -in @('create','append') -and !$AllowWrite) { Stop-Bridge 'WRITE_GATE_REQUIRED' }
    $app=New-Object -ComObject OneNote.Application
    Invoke-Bridge
    $state.ok=$true
    $state.Remove('mayHaveWritten')
} catch {
    if (!$state.Contains('error')) {
        $state.error='ONENOTE_OR_REQUEST_ERROR'
        $state.hresult='0x' + $_.Exception.HResult.ToString('X8')
    }
} finally {
    if ($null -ne $app -and [Runtime.InteropServices.Marshal]::IsComObject($app)) {
        [void][Runtime.InteropServices.Marshal]::ReleaseComObject($app)
    }
}
$state | ConvertTo-Json -Depth 5 -Compress
if (!$state.ok) { exit 1 }
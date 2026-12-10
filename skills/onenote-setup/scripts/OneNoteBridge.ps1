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

# Restrict errors to known codes. COM exceptions and partial results can contain
# page text, names, object IDs, links and filesystem paths.
function Get-Failure($exception) {
    $failure = [ordered]@{ok=$false; action=$state.action; mayHaveWritten=$state.mayHaveWritten}
    if ($state.Contains('error')) {
        $failure.error=$state.error
    } else {
        $failure.error='ONENOTE_OR_REQUEST_ERROR'
        $failure.hresult='0x' + $exception.HResult.ToString('X8')
    }
    return $failure
}

function Get-Field([string]$key, [int]$limit = 1024) {
    $prop = $req.PSObject.Properties[$key]
    if (!$prop -or $prop.Value -isnot [string] -or [string]::IsNullOrWhiteSpace($prop.Value) -or $prop.Value.Length -gt $limit) { Stop-Bridge "INVALID_$key" }
    $s = $prop.Value
    if ($key -ne 'text' -and ($s -ne $s.Trim() -or $s -match '[\x00-\x1f]')) { Stop-Bridge "INVALID_$key" }
    return [xml.xmlconvert]::VerifyXmlChars($s)
}

function Confirm-Request {
    if ($req -isnot [PSCustomObject]) { Stop-Bridge 'INVALID_REQUEST' }
    $action=Get-Field action 20
    $fields = @{
        'diagnose'=@()
        'list-notebooks'=@()
        'list-sections'=@('notebookId')
        'create-section'=@('notebookId','notebook','section')
        'verify'=@('notebookId','sectionId','pageId')
        'find'=@('notebook','section')
        'list'=@('notebookId','sectionId')
        'read'=@('notebookId','sectionId','pageId')
        'create'=@('notebookId','sectionId','title','recordKey','text')
        'append'=@('notebookId','sectionId','pageId','revision','recordKey','text')
    }
    if ([Array]::IndexOf(@($fields.Keys),$action) -lt 0) { Stop-Bridge 'INVALID_ACTION' }
    $state.action=$action
    if ($action -in @('create-section','create','append') -and !$AllowWrite) { Stop-Bridge 'WRITE_GATE_REQUIRED' }
    $allowed=@('action')+$fields[$action]
    foreach ($prop in $req.PSObject.Properties) {
        if ([Array]::IndexOf($allowed,$prop.Name) -lt 0) { Stop-Bridge 'UNEXPECTED_FIELD' }
    }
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

function Test-Blocked($node) {
    foreach ($e in $node.SelectNodes('ancestor-or-self::*')) {
        foreach ($attr in @('isRecycleBin','isInRecycleBin','isDeleted','isDeletedPages','locked','isLocked','isConflictPage')) {
            if ($e.GetAttribute($attr) -in @('true','1')) { return $true }
        }
    }
    return $false
}

function Confirm-Node($node) {
    if (!$node -or [string]::IsNullOrWhiteSpace($node.GetAttribute('ID'))) { Stop-Bridge 'INVALID_TARGET' }
    if (Test-Blocked $node) { Stop-Bridge 'INACCESSIBLE_OR_CONFLICT' }
    if (!$writing) { return }
    foreach ($e in $node.SelectNodes('ancestor-or-self::*')) {
        if ($e.GetAttribute('readOnly') -in @('true','1') -or $e.GetAttribute('isReadOnly') -in @('true','1')) { Stop-Bridge 'READ_ONLY' }
        if ($e.GetAttribute('areAllPagesAvailable') -in @('false','0')) { Stop-Bridge 'INCOMPLETE_SECTION' }
    }
}

function Get-Unique($tree, [string]$tag, [string]$attr, [string]$value) {
    $found = @($tree.GetElementsByTagName($tag,$ns) | Where-Object { $_.GetAttribute($attr).Equals($value) })
    if ($found.Count -ne 1) { Stop-Bridge ("EXPECTED_ONE_" + $tag.ToUpperInvariant() + "_FOUND_" + $found.Count) }
    Confirm-Node $found[0]
    return $found[0]
}

function Get-OpenBooks {
    $tree=Get-Tree '' 2  # hsNotebooks
    if ($tree.DocumentElement.LocalName -cne 'Notebooks') { Stop-Bridge 'INVALID_HIERARCHY' }
    return $tree
}

function Get-BookTree([string]$id) {
    $tree=Get-Tree $id 3  # hsSections
    $book=Get-Unique $tree Notebook ID $id
    if ($book -ne $tree.DocumentElement -or $tree.GetElementsByTagName('Notebook',$ns).Count -ne 1) { Stop-Bridge 'WRONG_NOTEBOOK' }
    return $tree
}

function Confirm-Section {
    $null=Get-Unique (Get-BookTree $bookId) Section ID $sectionId
}

function Get-PageTree {
    Confirm-Section
    $pages = Get-Tree $sectionId 4
    $root = Get-Unique $pages Section ID $sectionId
    if ($root -ne $pages.DocumentElement -or $pages.GetElementsByTagName('Section',$ns).Count -ne 1) { Stop-Bridge 'WRONG_SECTION' }
    return $pages
}

function Confirm-Page($tree,[string]$id) {
    $target = Get-Unique $tree Page ID $id
    if ($target.ParentNode.LocalName -ne 'Section' -or $target.ParentNode.GetAttribute('ID') -cne $sectionId) { Stop-Bridge 'WRONG_SECTION' }
}

function Get-SectionList($book) {
    foreach ($section in $book.GetElementsByTagName('Section',$ns)) {
        if (Test-Blocked $section) { continue }
        Confirm-Node $section
        $groups=@(foreach ($ancestor in $section.SelectNodes('ancestor::*')) {
            if ($ancestor -eq $book) { continue }
            if ($ancestor.NamespaceURI -cne $ns -or $ancestor.LocalName -cne 'SectionGroup') { Stop-Bridge 'INVALID_HIERARCHY' }
            $ancestor.GetAttribute('name')
        })
        [ordered]@{sectionId=$section.GetAttribute('ID'); name=$section.GetAttribute('name'); groups=$groups}
    }
}

function Confirm-SectionName([string]$name) {
    # Only a leaf name may be sent to OpenHierarchy. Also reject compatibility
    # forms of separators, URL escapes, device aliases and reserved extensions.
    foreach ($value in @($name,$name.Normalize([Text.NormalizationForm]::FormKC))) {
        if ($value -match '[\p{Cc}\p{Cf}\\/:*?"<>|#%]' -or $value -match '^[.\s]|[.\s]$' -or
            $value -match '^(CON|PRN|AUX|NUL|CONIN\$|CONOUT\$|COM[0-9]|LPT[0-9]) *(?:\.|$)' -or
            $value -match '\.(one|onetoc2|onepkg|onetmp)$') { Stop-Bridge 'INVALID_SECTION_NAME' }
    }
}

function Get-NameMatches($book,[string]$name) {
    $normalized=$name.Normalize([Text.NormalizationForm]::FormKC)
    foreach ($tag in @('Section','SectionGroup')) {
        foreach ($item in $book.GetElementsByTagName($tag,$ns)) {
            $other=$item.GetAttribute('name').Normalize([Text.NormalizationForm]::FormKC)
            if ([string]::Equals($other,$normalized,[StringComparison]::OrdinalIgnoreCase)) { $item; continue }
            # A renamed section can retain its old file name. Compare the leaf
            # already provided in hierarchy metadata without accessing its path.
            if ($tag -eq 'Section' -and $item.HasAttribute('path')) {
                $leaf=($item.GetAttribute('path') -split '[\\/]')[-1]
                $leaf=[uri]::UnescapeDataString($leaf).Normalize([Text.NormalizationForm]::FormKC)
                if ([string]::Equals($leaf,($normalized+'.one'),[StringComparison]::OrdinalIgnoreCase)) { $item }
            }
        }
    }
}

function New-RootSection {
    $expectedName=Get-Field notebook
    $name=Get-Field section 80
    Confirm-SectionName $name
    $open=Get-Unique (Get-OpenBooks) Notebook ID $bookId
    $before=(Get-BookTree $bookId).DocumentElement
    if (!$open.GetAttribute('name').Equals($expectedName) -or !$before.GetAttribute('name').Equals($expectedName)) {
        Stop-Bridge 'NOTEBOOK_NAME_MISMATCH'
    }
    if (@(Get-NameMatches $before $name).Count) { Stop-Bridge 'SECTION_NAME_COLLISION' }
    $oldIds=@(foreach ($item in $before.SelectNodes('descendant-or-self::*[@ID]')) { $item.GetAttribute('ID') })

    # cftSection=3. COM accepts a relative .one leaf and the parent notebook
    # ID. No XML, absolute path or existing object is submitted for editing.
    # OpenHierarchy is open-or-create, so never retry or claim atomic creation.
    [string]$resultId=''
    $state.mayHaveWritten=$true
    $null=$app.OpenHierarchy(($name+'.one'),$bookId,[ref]$resultId,3)
    if ([string]::IsNullOrWhiteSpace($resultId) -or $resultId -in $oldIds) { Stop-Bridge 'SECTION_VERIFY_FAILED' }
    $after=Get-BookTree $bookId
    $root=$after.DocumentElement
    $matchesByName=@(Get-NameMatches $root $name)
    $target=Get-Unique $after Section ID $resultId
    if (!$root.GetAttribute('name').Equals($expectedName) -or $matchesByName.Count -ne 1 -or
        $target.ParentNode -ne $root -or !$target.GetAttribute('name').Equals($name)) { Stop-Bridge 'SECTION_VERIFY_FAILED' }
    $state.sectionId=$resultId
    $state.verified=$true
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

function Set-ResultLink([string]$id) {
    # Some desktop clients cannot provide a link. The verified IDs remain usable.
    $state.link=$null
    $state.linkAvailable=$false
    [string]$url=''
    try { $null=$app.GetHyperlinkToObject($id,'',[ref]$url) }
    catch { return }
    if ($url -notmatch '^(onenote:|https://)\S' -or $url -match '[\x00-\x1f]') { return }
    $state.link=$url
    $state.linkAvailable=$true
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
    Confirm-Request
    $action=$state.action
    $writing=$action -in @('create-section','create','append')
    if ($action -in @('diagnose','list-notebooks')) {
        $books=(Get-OpenBooks).DocumentElement.GetElementsByTagName('Notebook',$ns)
        if ($action -eq 'diagnose') {
            $state.comAvailable=$true
            $state.hierarchyReadable=$true
            $state.notebookCount=$books.Count
        } else {
            $state.notebooks=@(foreach ($item in $books) {
                if (Test-Blocked $item) { continue }
                Confirm-Node $item
                [ordered]@{notebookId=$item.GetAttribute('ID'); name=$item.GetAttribute('name')}
            })
        }
        return
    }
    if ($action -eq 'find') {
        $bookName=Get-Field notebook
        $sectionName=Get-Field section
        $book=Get-Unique (Get-OpenBooks) Notebook name $bookName
        $bookId=$book.GetAttribute('ID')
        $section=Get-Unique (Get-BookTree $bookId) Section name $sectionName
        $state.notebookId=$bookId
        $state.sectionId=$section.GetAttribute('ID')
        return
    }
    $bookId=Get-Field notebookId
    $state.notebookId=$bookId
    if ($action -eq 'list-sections') {
        $state.sections=@(Get-SectionList (Get-BookTree $bookId).DocumentElement)
        return
    }
    if ($action -eq 'create-section') {
        New-RootSection
        return
    }
    $sectionId=Get-Field sectionId
    $state.sectionId=$sectionId
    if ($action -eq 'verify') {
        if ($req.PSObject.Properties['pageId']) {
            $pageId=Get-Field pageId
            Confirm-Page (Get-PageTree) $pageId
            $state.pageId=$pageId
        } else {
            Confirm-Section
        }
        $state.verified=$true
        return
    }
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
    if ($action -eq 'read') {
        $state.text=$page.text
        $state.title=$page.title
        $state.revision=$page.revision
        Set-ResultLink $pageId
        return
    }
    $titleXml=''
    if ($action -eq 'append') {
        $expected=Get-Field revision 80
        if (Test-Record $page) {
            $state.unchanged=$true
            $state.revision=$page.revision
            Set-ResultLink $pageId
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
    $finalTree=Get-PageTree
    Confirm-Page $finalTree $pageId
    if ($action -eq 'create') {
        # An independent writer may have used this title after the preflight.
        $sameTitle=@($finalTree.GetElementsByTagName('Page',$ns) | Where-Object { $_.GetAttribute('name') -eq $title })
        if ($sameTitle.Count -ne 1 -or !$sameTitle[0].GetAttribute('ID').Equals($pageId) -or
            !$sameTitle[0].GetAttribute('name').Equals($title)) { Stop-Bridge 'VERIFY_FAILED' }
    }
    $after=Read-Page $pageId
    if (!(Test-Record $after) -or ($action -eq 'create' -and !$after.title.Equals($title))) { Stop-Bridge 'VERIFY_FAILED' }
    $state.revision=$after.revision
    $state.unchanged=$false
    Set-ResultLink $pageId
}
# CLI
# Dot-sourcing loads only the functions for the offline tests.
if ($MyInvocation.InvocationName -eq '.') { return }
$app=$null
try {
    [Console]::OutputEncoding=[Text.UTF8Encoding]::new($false)
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion.Major -ne 5) { Stop-Bridge 'WINDOWS_POWERSHELL_REQUIRED' }
    if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') { Stop-Bridge 'STA_REQUIRED' }
    if ($Request -match '^(?:[\\/]{2}|[^:]+::)' -or $Request -match '^[^\\/]{2,}:') { Stop-Bridge 'LOCAL_JSON_REQUIRED' }
    $absolute=$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Request)
    if ($absolute -notmatch '^[A-Za-z]:\\' -or [IO.DriveInfo]::new([IO.Path]::GetPathRoot($absolute)).DriveType -ne 'Fixed') { Stop-Bridge 'LOCAL_JSON_REQUIRED' }
    $file=Get-Item -LiteralPath $absolute -ErrorAction Stop
    if ($file -isnot [IO.FileInfo] -or $file.Length -gt 262144 -or $file.FullName.StartsWith('\\')) { Stop-Bridge 'LOCAL_JSON_REQUIRED' }
    $raw=[IO.File]::ReadAllText($file.FullName,[Text.UTF8Encoding]::new($false,$true))
    if ($raw -notmatch '^\s*\{') { Stop-Bridge 'INVALID_REQUEST' }
    $req=$raw | ConvertFrom-Json
    Confirm-Request  # Check the action and write gate before opening COM.
    $app=New-Object -ComObject OneNote.Application
    Invoke-Bridge
    $state.ok=$true
    $state.Remove('mayHaveWritten')
} catch {
    $state=Get-Failure $_.Exception
} finally {
    if ($null -ne $app -and [Runtime.InteropServices.Marshal]::IsComObject($app)) {
        [void][Runtime.InteropServices.Marshal]::ReleaseComObject($app)
    }
}
$state | ConvertTo-Json -Depth 5 -Compress
if (!$state.ok) { exit 1 }

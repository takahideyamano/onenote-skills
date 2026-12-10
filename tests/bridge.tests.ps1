#requires -Version 5.1
# Offline contract tests. Run with Windows PowerShell 5.1, no OneNote or Pester required.
# powershell.exe -NoProfile -NonInteractive -STA -File .\tests\bridge.tests.ps1
Set-StrictMode -Version 2
$ErrorActionPreference='Stop'
$bridge=Join-Path $PSScriptRoot '..\skills\onenote-setup\scripts\OneNoteBridge.ps1'
# The dot-source guard skips the CLI entirely. This dummy path also fails its
# local-file check in case the guard is accidentally removed.
. $bridge -Request 'mock::no-request'

function Assert-True([bool]$condition,[string]$message) {
    if (!$condition) { throw $message }
}

$app=New-Object PSObject
$script:checks=0
$script:mode=''
$script:linkMode=''
$script:linkCalls=0
$script:sectionXml=''
$script:opens=0
$script:creates=0
$script:updates=0
$script:contentReads=0
$script:hierarchies=@()
$script:page='<one:Page xmlns:one="'+$ns+'" ID="P" lastModifiedTime="2026-01-10T06:05:04.000Z"><one:Title><one:OE><one:T><![CDATA[Sample title]]></one:T></one:OE></one:Title><one:Outline objectID="original"><one:Position x="20" y="110"/><one:Size width="50" height="50"/><one:OEChildren><one:OE><one:T><![CDATA[Sample body]]></one:T></one:OE></one:OEChildren></one:Outline></one:Page>'
$script:newPage=''
$script:topics=[ordered]@{}

Add-Member -InputObject $app -MemberType ScriptMethod -Name GetHierarchy -Value {
    param($id,$scope,$output,$schema)
    if ($schema -ne 2) { throw 'Expected xs2013' }
    $script:hierarchies+=@("$id/$scope")
    $tag='xmlns:one="'+$ns+'"'
    if ($scope -eq 2 -and !$id) {
        switch ($script:mode) {
            'com-error' { throw 'Sensitive example text and path' }
            'unsafe' { $output.Value='<!DOCTYPE x><one:Notebooks '+$tag+'/>'; return }
            'schema' { $output.Value='<Notebooks xmlns="urn:other"/>'; return }
            'empty' { $output.Value='<one:Notebooks '+$tag+'/>'; return }
            'layout' { $output.Value='<one:Notebooks '+$tag+'><one:Notebook ID="B" name="Sample book"/></one:Notebooks>'; return }
        }
        $output.Value='<one:Notebooks '+$tag+'><one:Notebook ID="B" name="Sample book" path="hidden-path"/><one:Notebook ID="B2" name="Second book"/></one:Notebooks>'
        return
    }
    if ($scope -eq 3 -and $id -ceq 'B') {
        $flag=switch ($script:mode) {
            'readonly' { ' isReadOnly="true"' }
            'locked' { ' isLocked="true"' }
            default { '' }
        }
        $other=if ($script:mode -eq 'mixed') { '<one:Notebook ID="B2" name="Second book"><one:Section ID="other" name="Unrelated"/></one:Notebook>' } else { '' }
        $output.Value='<one:Notebook '+$tag+' ID="B" name="Sample book"'+$flag+'>'+
            '<one:Section ID="S" name="Inbox" path="hidden-path/Old%20Name.one"/>'+
            '<one:SectionGroup ID="G" name="Projects"><one:SectionGroup ID="G2" name="Spring">'+
            '<one:Section ID="T" name="Notes"/></one:SectionGroup></one:SectionGroup>'+
            '<one:SectionGroup ID="G3" name="Summer"><one:Section ID="U" name="Notes"/></one:SectionGroup>'+
            '<one:SectionGroup ID="G4" name="Trash" isRecycleBin="true"><one:Section ID="V" name="Deleted"/></one:SectionGroup>'+
            '<one:Section ID="L" name="Protected" locked="true"/>'+
            '<one:Section ID="D" name="Discarded" isDeletedPages="true"/>'+$other+$script:sectionXml+'</one:Notebook>'
        return
    }
    if ($scope -eq 4 -and $script:mode -eq 'layout' -and $id -cin @('DOC','MEM')) {
        $pages=''
        if ($id -ceq 'MEM') {
            foreach ($entry in $script:topics.GetEnumerator()) {
                $title=([xml]$entry.Value).DocumentElement.SelectSingleNode("*[local-name()='Title']")
                $name=if ($title) { [Security.SecurityElement]::Escape([Net.WebUtility]::HtmlDecode($title.InnerText)) } else { '' }
                $pages+='<one:Page ID="'+$entry.Key+'" name="'+$name+'"/>'
            }
        }
        $output.Value='<one:Section '+$tag+' ID="'+$id+'">'+$pages+'</one:Section>'
        return
    }
    if ($scope -eq 4 -and $id -ceq 'S') {
        $extra=''
        if ($script:newPage) {
            $extra='<one:Page ID="N" name=""/>'
            if ($script:newPage.Contains('<one:Title')) {
                $extra=switch ($script:mode) {
                    'concurrent-title' { '<one:Page ID="N" name="New page"/><one:Page ID="Q" name="New page"/>' }
                    'changed-case' { '<one:Page ID="N" name="NEW PAGE"/>' }
                    'wrong-owner' { '<one:Page ID="N" name="Other"/><one:Page ID="Q" name="New page"/>' }
                    'missing-title' { '<one:Page ID="N" name=""/>' }
                    default { '<one:Page ID="N" name="New page"/>' }
                }
            }
        }
        $flag=if ($script:mode -eq 'incomplete') { ' areAllPagesAvailable="false"' } else { '' }
        $output.Value='<one:Section '+$tag+' ID="S"'+$flag+'><one:Page ID="P" name="Sample title"/>'+$extra+'</one:Section>'
        return
    }
    throw 'Unexpected hierarchy request'
}

Add-Member -InputObject $app -MemberType ScriptMethod -Name OpenHierarchy -Value {
    param($leaf,$parent,$output,$kind)
    $script:opens++
    if ($parent -cne 'B' -or $kind -ne 3) { throw 'Unexpected creation arguments' }
    if ($script:mode -eq 'layout') {
        switch -CaseSensitive ($leaf) {
            'Documents.one' { $output.Value='DOC'; $script:sectionXml+='<one:Section ID="DOC" name="Documents"/>' }
            'Memories.one' { $output.Value='MEM'; $script:sectionXml+='<one:Section ID="MEM" name="Memories"/>' }
            default { throw 'Unexpected layout section' }
        }
        return
    }
    if ($leaf -cne 'Research & practice.one') { throw 'Unexpected section leaf' }
    $output.Value='NEW'
    $child='<one:Section ID="NEW" name="Research &amp; practice"/>'
    $script:sectionXml=switch ($script:mode) {
        'uncertain' { throw 'Sensitive exception carrying user data' }
        'old-id' { $output.Value='S'; '' }
        'empty-id' { $output.Value=''; '' }
        'absent' { '' }
        'nested' { '<one:SectionGroup ID="G5" name="Group">'+$child+'</one:SectionGroup>' }
        'renamed' { '<one:Section ID="NEW" name="Different name"/>' }
        'duplicate' { $child+'<one:Section ID="NEW2" name="Research &amp; practice"/>' }
        default { $child }
    }
}

Add-Member -InputObject $app -MemberType ScriptMethod -Name GetPageContent -Value {
    param($id,$output,$pi,$schema)
    $script:contentReads++
    if ($pi -ne 0 -or $schema -ne 2) { throw 'Unexpected page options' }
    if ($id -ceq 'P') { $output.Value=$script:page }
    elseif ($id -ceq 'N') { $output.Value=$script:newPage }
    elseif ($script:topics.Contains($id)) { $output.Value=$script:topics[$id] }
    else { throw 'Unexpected page' }
}
Add-Member -InputObject $app -MemberType ScriptMethod -Name CreateNewPage -Value {
    param($id,$output,$style)
    $script:creates++
    if ($script:mode -eq 'layout' -and $id -ceq 'MEM' -and $style -eq 1) {
        $newId='M'+($script:topics.Count+1)
        $script:topics[$newId]='<one:Page xmlns:one="'+$ns+'" ID="'+$newId+'" lastModifiedTime="2026-01-10T06:05:05.000Z"></one:Page>'
        $output.Value=$newId
        return
    }
    if ($style -ne 1 -or $id -cne 'S') { throw 'Unexpected page creation' }
    $script:newPage='<one:Page xmlns:one="'+$ns+'" ID="N" lastModifiedTime="2026-01-10T06:05:05.000Z"></one:Page>'
    $output.Value='N'
}
Add-Member -InputObject $app -MemberType ScriptMethod -Name GetHyperlinkToObject -Value {
    param($id,$obj,$output)
    $script:linkCalls++
    switch ($script:linkMode) {
        'missing' { $output.Value=''; return }
        'error' { throw 'Sensitive exception from hyperlink lookup' }
        'invalid' { $output.Value='file:///hidden-path'; return }
    }
    $output.Value='onenote:fixture/'+$id
}
Add-Member -InputObject $app -MemberType ScriptMethod -Name UpdatePageContent -Value {
    param($xml,$date,$schema,$force)
    $script:updates++
    if ($force -or $schema -ne 2 -or !$date -or $xml.Contains('original')) { throw 'Unsafe update' }
    if ($script:mode -eq 'uncertain') { throw 'Sensitive data from COM' }
    if ($script:mode -eq 'missing-update') { return }
    $root=([xml]$xml).DocumentElement
    if ($root.GetAttribute('ID') -ceq 'P') {
        if ($xml.Contains('one:Title') -or !$xml.Contains('y="178"')) { throw 'Layout or title changed' }
        $script:page=$script:page.Replace('</one:Page>',$root.InnerXml+'</one:Page>').Replace('06:05:04','06:05:06')
    } elseif ($root.GetAttribute('ID') -ceq 'N') {
        $script:newPage=$script:newPage.Replace('</one:Page>',$root.InnerXml+'</one:Page>')
    } elseif ($script:topics.Contains($root.GetAttribute('ID'))) {
        # Model the size and new revision OneNote returns after laying out each outline.
        $id=$root.GetAttribute('ID')
        $saved=[xml]$script:topics[$id]
        $revision=$saved.DocumentElement.GetAttribute('lastModifiedTime')
        if ($date -ne [Xml.XmlConvert]::ToDateTime($revision,[Xml.XmlDateTimeSerializationMode]::Utc)) { throw 'Wrong revision' }
        $saved.DocumentElement.SetAttribute('lastModifiedTime',$date.AddSeconds(1).ToString('yyyy-MM-ddTHH:mm:ss.fffZ',$invariant))
        $delta=$root.InnerXml.Replace('<one:OEChildren>','<one:Size width="300" height="58"/><one:OEChildren>')
        $script:topics[$id]=$saved.OuterXml.Replace('</one:Page>',$delta+'</one:Page>')
    } else { throw 'Update outside the selected section' }
}

function Test-Request([hashtable]$data,[string]$expected='', [switch]$write, [switch]$uncertain) {
    $script:state=[ordered]@{ok=$false; action=''; mayHaveWritten=$false}
    $req=$data | ConvertTo-Json -Compress | ConvertFrom-Json
    $AllowWrite=$write
    try {
        $unexpected=@(Invoke-Bridge)
        Assert-True ($unexpected.Count -eq 0) 'Extra data escaped to the output stream'
        $state.ok=$true
        $state.Remove('mayHaveWritten')
    } catch {
        if (!$expected) { throw }
        $script:state=Get-Failure $_.Exception
        Assert-True ($state.error -ceq $expected) "Expected $expected, received $($state.error)"
        Assert-True ($state.mayHaveWritten -eq [bool]$uncertain) 'Incorrect uncertainty flag'
        foreach ($key in $state.Keys) {
            Assert-True ($key -in @('ok','action','error','hresult','mayHaveWritten')) 'Private result field in an error'
        }
    }
    if ($expected -and $state.ok) { throw "Expected $expected" }
    $script:json=$state | ConvertTo-Json -Depth 5 -Compress
    if (!$state.ok) { Assert-True ($script:json -notmatch 'Sensitive|hidden-path|Sample |fixture') 'Error disclosed a private value' }
    $script:checks++
}

# Diagnostics and discovery never request page content or expose unrelated data.
Test-Request @{action='diagnose'}
Assert-True ($state.comAvailable -and $state.hierarchyReadable -and $state.notebookCount -eq 2) 'Wrong diagnostic status'
Assert-True ($state.Count -eq 5 -and ($script:hierarchies -join ',') -ceq '/2') 'Unexpected diagnostic fields or scope'
Test-Request @{action='list-notebooks'}
Assert-True ($state.notebooks.Count -eq 2 -and $state.notebooks[0].name -ceq 'Sample book' -and $state.notebooks[0].notebookId -ceq 'B') 'Wrong notebook list'
Assert-True ($state.notebooks[0].Count -eq 2 -and !$script:json.Contains('hidden-path')) 'Excess notebook metadata'
$script:mode='empty'
Test-Request @{action='list-notebooks'}
Assert-True ($script:json.Contains('"notebooks":[]')) 'Empty list must be a JSON array'
$script:mode='unsafe'
Test-Request @{action='diagnose'} 'EMPTY_OR_UNSAFE_XML'
$script:mode='schema'
Test-Request @{action='diagnose'} 'SCHEMA_MISMATCH'
$script:mode='com-error'
Test-Request @{action='diagnose'} 'ONENOTE_OR_REQUEST_ERROR'
$script:mode=''
Test-Request @{action='Sensitive'} 'INVALID_ACTION'
Test-Request @{action=('cre'+[char]0xAD+'ate')} 'INVALID_ACTION'
$callCount=$script:hierarchies.Count
foreach ($actionName in @('find','list','read','create','append')) {
    Test-Request @{action=$actionName;extra='ignored'} 'UNEXPECTED_FIELD' -Write
}
Test-Request @{action='list';NotebookId='B';sectionId='S'} 'UNEXPECTED_FIELD'
Assert-True ($script:hierarchies.Count -eq $callCount) 'Invalid fields reached COM'
Test-Request @{action='list-sections'} 'INVALID_notebookId'
$script:hierarchies=@()
Test-Request @{action='list-sections';notebookId='B'}
Assert-True (($script:hierarchies -join ',') -ceq 'B/3' -and $state.sections.Count -eq 3) 'Wrong section scope'
Assert-True ($state.sections[0].groups.Count -eq 0 -and ($state.sections[1].groups -join '/') -ceq 'Projects/Spring') 'Incorrect group path'
Assert-True ($state.sections[2].sectionId -ceq 'U' -and $script:json -notmatch 'Second book|hidden-path|Protected|Deleted') 'Excess section metadata'
$script:mode='mixed'
Test-Request @{action='list-sections';notebookId='B'} 'WRONG_NOTEBOOK'
$script:mode=''
Test-Request @{action='find';notebook='Sample book';section='Inbox'}
Assert-True ($state.notebookId -ceq 'B' -and $state.sectionId -ceq 'S') 'Wrong target IDs'
Test-Request @{action='find';notebook='Sample book';section='Notes'} 'EXPECTED_ONE_SECTION_FOUND_2'
Test-Request @{action='find';notebook='Sample book';section='Missing'} 'EXPECTED_ONE_SECTION_FOUND_0'
$ids=@{notebookId='B';sectionId='S'}
Test-Request ($ids+@{action='verify'})
Assert-True ($state.verified -and $script:hierarchies -notcontains 'S/4') 'Section verification requested pages'
Test-Request ($ids+@{action='verify';pageId='P'})
Assert-True ($state.verified -and $state.pageId -ceq 'P' -and $state.Count -eq 6 -and !$script:contentReads) 'Page verification exposed content'
Test-Request ($ids+@{action='verify';pageId='missing'}) 'EXPECTED_ONE_PAGE_FOUND_0'
Test-Request @{action='verify';notebookId='B';sectionId='L'} 'INACCESSIBLE_OR_CONFLICT'
Test-Request @{action='verify';notebookId='B';sectionId='V'} 'INACCESSIBLE_OR_CONFLICT'
Test-Request @{action='verify';notebookId='B';sectionId='D'} 'INACCESSIBLE_OR_CONFLICT'

# Validate the write gate, exact parent, leaf and collisions before calling COM.
$new=@{action='create-section';notebookId='B';notebook='Sample book';section='Research & practice'}
Test-Request $new 'WRITE_GATE_REQUIRED'
Test-Request ($new+@{allowWrite=$true}) 'WRITE_GATE_REQUIRED'
Test-Request ($new+@{group='Projects'}) 'UNEXPECTED_FIELD' -Write
Test-Request ($new+@{path='folder'}) 'UNEXPECTED_FIELD' -Write
$bad=$new.Clone()
$bad.notebookId='missing'
Test-Request $bad 'EXPECTED_ONE_NOTEBOOK_FOUND_0' -Write
$bad=$new.Clone()
$bad.notebook='sample book'
Test-Request $bad 'NOTEBOOK_NAME_MISMATCH' -Write
$bad=$new.Clone()
$bad.section='x'*81
Test-Request $bad 'INVALID_section' -Write
$bad.section=' item'
Test-Request $bad 'INVALID_section' -Write
foreach ($leaf in @('../item','..\item','C:\item','//host','file.one','A%2FB','LPT1','notes.','Bad?','A#B','x|y','x"y','x<y','x*y','x:y',('a'+[char]0xFF0F+'b'))) {
    $bad.section=$leaf
    Test-Request $bad 'INVALID_SECTION_NAME' -Write
}
foreach ($leaf in @('inbox','Projects','NOTES','Deleted','Protected','Old Name',([string][char]0xFF29+'nbox'))) {
    $bad.section=$leaf
    Test-Request $bad 'SECTION_NAME_COLLISION' -Write
}
$script:mode='readonly'
Test-Request $new 'READ_ONLY' -Write
$script:mode='locked'
Test-Request $new 'INACCESSIBLE_OR_CONFLICT' -Write
Assert-True (!$script:opens -and !$script:creates -and !$script:updates -and !$script:contentReads) 'Preflight performed a write or read content'
foreach ($case in @('old-id','empty-id','absent','nested','renamed','duplicate','uncertain')) {
    $script:sectionXml=''
    $script:mode=$case
    $expected=switch ($case) {
        'uncertain' { 'ONENOTE_OR_REQUEST_ERROR' }
        'absent' { 'EXPECTED_ONE_SECTION_FOUND_0' }
        default { 'SECTION_VERIFY_FAILED' }
    }
    $before=$script:opens
    Test-Request $new $expected -Write -Uncertain
    Assert-True ($script:opens -eq ($before+1)) 'Retried an uncertain section write'
}
$script:mode=''
$script:sectionXml=''
Test-Request $new -Write
Assert-True ($state.verified -and $state.sectionId -ceq 'NEW' -and $state.notebookId -ceq 'B') 'Section was not verified'
Test-Request $new 'SECTION_NAME_COLLISION' -Write
Assert-True ($script:opens -eq 8 -and !$script:contentReads) 'Duplicate section write or page read'

# Model a setup interrupted after the first approved section. Each request
# starts with a fresh write gate, while the mock notebook retains its contents.
$script:mode='layout'
$script:sectionXml=''
$before=$script:opens
Test-Request @{action='list-notebooks'}
Assert-True ($state.notebooks.Count -eq 1 -and $state.notebooks[0].notebookId -ceq 'B') 'Expected a single open notebook'
$discover=@{action='list-sections';notebookId='B'}
Test-Request $discover
$originalSections=$state.sections | ConvertTo-Json -Compress -Depth 4
Assert-True ($state.sections[0].name -ceq 'Inbox' -and $state.sections[0].sectionId -ceq 'S') 'Missing unrelated section'
$rootWrite=@{action='create-section';notebookId='B';notebook='Sample book'}
$documents=$rootWrite+@{section='Documents'}
$memories=$rootWrite+@{section='Memories'}
Test-Request $documents -Write
Assert-True ($state.verified -and $state.sectionId -ceq 'DOC' -and $state.notebookId -ceq 'B') 'Documents was not verified'
Test-Request $memories 'WRITE_GATE_REQUIRED'
Test-Request $discover
$found=@($state.sections | Where-Object { $_.name -ceq 'Documents' })
Assert-True ($found.Count -eq 1 -and $found[0].sectionId -ceq 'DOC' -and !$found[0].groups.Count -and
    !@($state.sections | Where-Object { $_.name -ceq 'Memories' }).Count) 'Incorrect layout after interruption'
Test-Request @{action='verify';notebookId='B';sectionId=$found[0].sectionId}
Assert-True ($state.verified -and $script:opens -eq ($before+1)) 'Rechecking Documents repeated a write'
Test-Request $memories -Write
Assert-True ($state.verified -and $state.sectionId -ceq 'MEM' -and $state.notebookId -ceq 'B') 'Memories was not verified'
$memoryIds=@{notebookId=$state.notebookId;sectionId=$state.sectionId}

# Check the finished layout and a later read-only rerun using rediscovered IDs.
foreach ($pass in 1..2) {
    Test-Request $discover
    $sections=$state.sections
    $untouched=$sections | Where-Object { $_.sectionId -cnotin @('DOC','MEM') } | ConvertTo-Json -Compress -Depth 4
    Assert-True ($untouched -ceq $originalSections) 'Setup changed unrelated sections or groups'
    foreach ($target in @(@{name='Documents';id='DOC'},@{name='Memories';id='MEM'})) {
        $found=@($sections | Where-Object { $_.name -ceq $target.name })
        Assert-True ($found.Count -eq 1 -and !$found[0].groups.Count -and $found[0].sectionId -ceq $target.id) 'Wrong root section'
        $destination=@{notebookId='B';sectionId=$found[0].sectionId}
        Test-Request ($destination+@{action='verify'})
        Assert-True ($state.verified -and $state.sectionId -ceq $target.id) 'Section failed re-verification'
        Test-Request ($destination+@{action='list'})
        Assert-True (!$state.pages.Count) 'Unexpected pages in a new section'
    }
}
Test-Request $documents 'SECTION_NAME_COLLISION' -Write
Test-Request ($rootWrite+@{section='memories'}) 'SECTION_NAME_COLLISION' -Write
Assert-True ($script:opens -eq ($before+2) -and !$script:creates -and !$script:updates -and !$script:contentReads) 'Unexpected layout write or content read'

# Save the first decision only after authorization. A separate topic must stay independent.
$topic=$memoryIds+@{action='create';title='Release schedule';recordKey='release-1';text='Publish on Tuesdays.'}
Test-Request $topic 'WRITE_GATE_REQUIRED'
Assert-True (!$script:creates -and !$script:updates) 'Created a topic without authorization'
Test-Request $topic -Write
$firstId=$state.pageId
Assert-True ($firstId -and $state.sectionId -ceq $memoryIds.sectionId -and !$state.unchanged) 'First topic was not created in Memories'
Test-Request ($memoryIds+@{action='create';title='Writing preferences';recordKey='style-1';text='Use short paragraphs.'}) -Write
$otherId=$state.pageId
$otherPage=$script:topics[$otherId]
Assert-True ($otherId -cne $firstId -and $otherPage) 'Second topic did not get a separate page'

# Rediscover the page by its exact title and read its current revision before appending.
Test-Request ($memoryIds+@{action='list'})
$matchesByTitle=@($state.pages | Where-Object { $_.title -ceq $topic.title })
Assert-True ($state.pages.Count -eq 2 -and $matchesByTitle.Count -eq 1 -and $matchesByTitle[0].pageId -ceq $firstId) 'Cannot rediscover a unique topic'
$selected=$memoryIds+@{pageId=$matchesByTitle[0].pageId}
Test-Request ($selected+@{action='read'})
Assert-True ($state.title -ceq $topic.title -and $state.text.EndsWith($topic.text)) 'Wrong decision on the selected page'
$change=$selected+@{action='append';revision=$state.revision;recordKey='release-2';text='Publish on Thursdays to allow time for review.'}
Test-Request $change -Write
Assert-True (!$state.unchanged -and $state.pageId -ceq $firstId -and $state.revision -cne $change.revision) 'Decision update was not verified'
$newRevision=$state.revision
Test-Request $change -Write
Assert-True ($state.unchanged -and $state.revision -ceq $newRevision) 'Repeated decision changed the page'
Test-Request $topic 'TITLE_ALREADY_EXISTS' -Write
Test-Request ($selected+@{action='read'})
$lines=$state.text -split "`n"
Assert-True ($state.title -ceq $topic.title -and $state.revision -ceq $newRevision -and $lines.Count -eq 4 -and
    $lines[0] -cmatch '^\d{4}-\d\d-\d\d \[release-1\]$' -and $lines[1] -ceq $topic.text -and
    $lines[2] -cmatch '^\d{4}-\d\d-\d\d \[release-2\]$' -and $lines[3] -ceq $change.text) 'Expected each decision exactly once in order'
Test-Request ($memoryIds+@{action='list'})
Assert-True ($state.pages.Count -eq 2 -and $script:creates -eq 2 -and $script:updates -eq 3 -and
    $script:topics[$otherId] -ceq $otherPage) 'Duplicate write or change to an unrelated topic'
$script:mode=''
$script:sectionXml=''
$script:creates=0
$script:updates=0

# Page operations retain the original append-only contract.
Test-Request ($ids+@{action='list'})
Assert-True ($state.pages.Count -eq 1 -and $state.pages[0].title -ceq 'Sample title') 'Page list failed'
Test-Request ($ids+@{action='read';pageId='wrong'}) 'EXPECTED_ONE_PAGE_FOUND_0'
Test-Request ($ids+@{action='read';pageId='P'})
Assert-True ($state.text -ceq 'Sample body' -and $state.linkAvailable -and $state.link -ceq 'onenote:fixture/P') 'Page read failed'
foreach ($testLink in @('missing','invalid','error')) {
    $script:linkMode=$testLink
    Test-Request ($ids+@{action='read';pageId='P'})
    Assert-True (!$state.linkAvailable -and $null -eq $state.link -and $state.pageId -ceq 'P' -and
        $state.text -ceq 'Sample body' -and $script:json -notmatch 'Sensitive|hidden-path') 'Read required a hyperlink or leaked an error'
}
$payload=$ids+@{action='append';pageId='P';text="Example <T> & ]]> xyz";recordKey='ABC-001';revision=$state.revision}
$payload.text+=[Environment]::NewLine+[char]0x03B1
Test-Request $payload 'WRITE_GATE_REQUIRED'
Test-Request $payload -Write
Assert-True (!$state.unchanged -and $script:updates -eq 1 -and $script:page.Contains('original')) 'Append failed'
Assert-True (!$state.linkAvailable -and $null -eq $state.link -and $state.pageId -ceq 'P' -and $state.revision) 'Append required a link'
$script:linkMode='missing'
Test-Request $payload -Write
Assert-True ($state.unchanged -and $script:updates -eq 1) 'Repeated append created a duplicate'
Assert-True (!$state.linkAvailable -and $null -eq $state.link) 'Repeated append required a link'
$payload.text='Second record'
Test-Request $payload 'RECORD_KEY_CONFLICT' -Write
$payload.recordKey='ABC-002'
Test-Request $payload 'STALE_REVISION' -Write
$payload.revision='2026-01-10T06:05:06.000Z'
Test-Request $payload 'UNKNOWN_PAGE_LAYOUT' -Write
$create=$ids+@{action='create';title='New page';text='First record';recordKey='new-1'}
Test-Request $create 'WRITE_GATE_REQUIRED'
$script:mode='incomplete'
Test-Request $create 'INCOMPLETE_SECTION' -Write
$script:mode=''
$script:linkMode='error'
Test-Request $create -Write
Assert-True ($state.pageId -ceq 'N' -and $script:updates -eq 2) 'Page creation failed'
Assert-True (!$state.linkAvailable -and $null -eq $state.link -and $state.revision) 'Page creation required a link'
Test-Request $create 'TITLE_ALREADY_EXISTS' -Write
Assert-True ($script:creates -eq 1) 'Duplicate creation'
$script:page=$script:page.Replace('y="178" />', 'y="178" /><one:Size width="300" height="58"/>')
$script:mode='uncertain'
Test-Request $payload 'ONENOTE_OR_REQUEST_ERROR' -Write -Uncertain
$script:mode='missing-update'
Test-Request $payload 'VERIFY_FAILED' -Write -Uncertain
Assert-True ($script:updates -eq 4) 'Retried an uncertain page write'
# Simulate independent page creations in fresh fixtures. An uncertain result
# must never trigger a second write or an attempt to look up a link.
$linkCallsBefore=$script:linkCalls
foreach ($case in @('concurrent-title','wrong-owner','changed-case','missing-title')) {
    $script:newPage=''
    $script:mode=$case
    $beforeCreates=$script:creates
    $beforeUpdates=$script:updates
    Test-Request $create 'VERIFY_FAILED' -Write -Uncertain
    Assert-True ($script:creates -eq ($beforeCreates+1) -and $script:updates -eq ($beforeUpdates+1) -and
        $script:linkCalls -eq $linkCallsBefore) 'Retried a write or relied on a link after failed verification'
}
$script:newPage=''
$script:mode=''
$script:linkMode=''
Test-Request $create -Write
Assert-True ($state.linkAvailable -and $state.link -ceq 'onenote:fixture/N') 'Missing link on a successful create'
Write-Output "PASS $script:checks offline OneNote bridge cases"

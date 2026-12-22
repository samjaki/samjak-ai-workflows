# Outlook unread scan (read-only)
# Reads the default Inbox of the signed-in Outlook desktop profile on Windows and writes
# up to 150 unread messages (sender, subject, a 400-character body preview, received time)
# to %USERPROFILE%\OutlookUnreadScan\unread_meta.tsv for triage. It does not send, move,
# delete or mark anything as read.
# Run: powershell -ExecutionPolicy Bypass -File .\outlook-unread-scan.ps1


$ErrorActionPreference = "Stop"
try {
  $outlook = [Runtime.InteropServices.Marshal]::GetActiveObject("Outlook.Application")
  Write-Output "CONNECTED: existing Outlook instance"
} catch {
  $outlook = New-Object -ComObject Outlook.Application
  Write-Output "CONNECTED: new Outlook COM"
}
$ns = $outlook.GetNamespace("MAPI")
$inbox = $ns.GetDefaultFolder(6)
Write-Output ("Inbox total items: " + $inbox.Items.Count)
$unread = $inbox.Items.Restrict("[Unread]=true")
$unread.Sort("[ReceivedTime]", $true)
Write-Output ("Unread count: " + $unread.Count)
$outDir = Join-Path $env:USERPROFILE "OutlookUnreadScan"
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }
$metaPath = Join-Path $outDir "unread_meta.tsv"
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("EntryID`tReceived`tSenderName`tSenderEmail`tToCount`tCCCount`tSubject`tBodyPreview`tConversationID`tHasAttachments")
$i = 0
$max = [Math]::Min(150, $unread.Count)
foreach ($m in $unread) {
  $i++
  if ($i -gt $max) { break }
  try {
    $subj = ($m.Subject -replace "[`t`r`n]+"," ").Trim()
    $preview = ""
    try {
      $preview = (($m.Body -replace "[`t`r`n]+"," ").Trim())
      if ($preview.Length -gt 400) { $preview = $preview.Substring(0,400) }
    } catch {}
    $senderEmail = ""
    try { $senderEmail = $m.SenderEmailAddress } catch {}
    $senderName = ""
    try { $senderName = $m.SenderName } catch {}
    $toCount = 0; $ccCount = 0
    try { if ($m.To) { $toCount = ($m.To -split ";").Count } } catch {}
    try { if ($m.CC) { $ccCount = ($m.CC -split ";").Count } } catch {}
    $conv = ""
    try { $conv = $m.ConversationID } catch {}
    $hasAtt = 0
    try { $hasAtt = [int]$m.Attachments.Count } catch {}
    $rec = ""
    try { $rec = $m.ReceivedTime.ToString("yyyy-MM-dd HH:mm:ss") } catch {}
    $eid = $m.EntryID
    $lines.Add(($eid + "`t" + $rec + "`t" + ($senderName -replace "[`t`r`n]"," ") + "`t" + ($senderEmail -replace "[`t`r`n]"," ") + "`t" + $toCount + "`t" + $ccCount + "`t" + $subj + "`t" + $preview + "`t" + $conv + "`t" + $hasAtt))
  } catch {
    Write-Output ("SKIP_ITEM: " + $_.Exception.Message)
  }
}
[IO.File]::WriteAllLines($metaPath, $lines)
Write-Output ("Wrote meta rows: " + ($lines.Count - 1) + " to " + $metaPath)
Write-Output ("Now: " + (Get-Date).ToString("yyyy-MM-dd HH:mm:ss zzz"))

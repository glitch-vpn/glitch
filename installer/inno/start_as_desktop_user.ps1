# Starts a program through the desktop's own shell, so it runs as the person
# signed in and unelevated even when this process is elevated. Exit 0 when the
# shell was asked, 1 when the session has no desktop shell.
param(
  [Parameter(Mandatory)][string]$File,
  [string]$Arguments = '',
  [string]$Folder = ''
)

$ErrorActionPreference = 'Stop'
try {
  $windows = (New-Object -ComObject Shell.Application).Windows()
  $empty = New-Object -TypeName System.Object
  $emptyRoot = New-Object -TypeName System.Object
  $handle = 0
  # SWC_DESKTOP = 8, SWFO_NEEDDISPATCH = 1
  $desktop = $windows.FindWindowSW([ref]$empty, [ref]$emptyRoot, 8, [ref]$handle, 1)
  if ($null -eq $desktop) { exit 1 }
  $desktop.Document.Application.ShellExecute($File, $Arguments, $Folder, 'open', 1)
  exit 0
} catch {
  exit 1
}

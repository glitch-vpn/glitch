# Exit 0 when the account this process runs as is the one signed in at the
# desktop of its session: the desktop shell's owner. Exit 1 when it is another,
# which an uninstaller elevated with another administrator's credentials is, and
# 2 when it cannot be told.
$ErrorActionPreference = 'Stop'
try {
  $session = (Get-Process -Id $PID).SessionId
  $shell = Get-CimInstance Win32_Process -Filter "Name = 'explorer.exe'" |
    Where-Object { $_.SessionId -eq $session } | Select-Object -First 1
  if ($null -eq $shell) { exit 2 }
  $owner = Invoke-CimMethod -InputObject $shell -MethodName GetOwnerSid
  if ($owner.ReturnValue -ne 0) { exit 2 }
  $me = [System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value
  if ($owner.Sid -eq $me) { exit 0 } else { exit 1 }
} catch {
  exit 2
}

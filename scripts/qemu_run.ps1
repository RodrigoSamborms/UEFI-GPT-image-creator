param(
  [string]$Image = "test.hdd",
  [string]$Ovmf = "",
  [string]$Mem = "512M",
  [switch]$DryRun
)

# Try to auto-find OVMF if not provided
if (-not $Ovmf) {
  $candidates = @(
    "$env:ProgramFiles\OVMF\OVMF.fd",
    "$env:ProgramFiles\qemu\OVMF.fd",
    "C:\Program Files\qemu\ovmf-x86_64.bin"
  )
  foreach ($c in $candidates) {
    if (Test-Path $c) { $Ovmf = $c; break }
  }
}

$qemu = "qemu-system-x86_64.exe"
$cmd = @($qemu, "-drive", "file=$Image,format=raw,if=virtio", "-m", $Mem, "-net", "none")
if ($Ovmf) { $cmd += @("-bios", $Ovmf) }

if ($DryRun) { Write-Output "Dry run: $($cmd -join ' ')"; exit 0 }

Start-Process -FilePath $qemu -ArgumentList ($cmd[1..($cmd.Length-1)] ) -NoNewWindow

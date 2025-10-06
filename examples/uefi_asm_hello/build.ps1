Param()
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $here

$fasm = "fasm.exe"
if (-not (Get-Command $fasm -ErrorAction SilentlyContinue)) {
    Write-Error "fasm.exe not found in PATH. Install FASM and try again."
    exit 1
}

Write-Host "Assembling hello.asm -> hello.dll"
Start-Process -NoNewWindow -Wait -FilePath $fasm -ArgumentList @('hello.asm','hello.dll')

Copy-Item -Path hello.dll -Destination hello.efi -Force

Write-Host "Generated hello.efi. To test in QEMU put it at /EFI/BOOT/BOOTX64.EFI inside a FAT32 image." 

Param(
    [string] $Image = "uefi-hello.img",
    [string] $OvmfPath = $null
)

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $ScriptDir

if (-not $OvmfPath) {
    $common = @("C:\Program Files\OVMF\OVMF_CODE.fd", "C:\Program Files (x86)\OVMF\OVMF_CODE.fd")
    foreach ($p in $common) { if (Test-Path $p) { $OvmfPath = $p; break } }
}

if (-not $OvmfPath) {
    Write-Error "OVMF not found. Please provide -OvmfPath path to OVMF_CODE.fd"
    return
}

if (-not (Test-Path $Image)) {
    Write-Error "Image $Image not found. Run build.sh or create a FAT image with BOOTX64.EFI inside."
    return
}

$qemu = "qemu-system-x86_64"
$qemuArgs = @('-bios', $OvmfPath, '-drive', "file=$Image,format=raw,if=virtio", '-m', '512M', '-net', 'none')

Write-Host "Running:" $qemu $qemuArgs -Separator ' '
& $qemu @qemuArgs

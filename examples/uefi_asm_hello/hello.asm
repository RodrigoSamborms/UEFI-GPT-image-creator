format pe64 dll efi
entry main

include 'efi.inc'

section '.text' code readable executable

main:
  ; reserve shadow space for 4 x 8 bytes (Windows x64 ABI / UEFI convention)
  sub rsp, 32

  ; save incoming parameters
  mov [Handle], rcx        ; ImageHandle
  mov [SystemTable], rdx   ; SystemTable

  ; load SystemTable->ConOut
  mov rax, [SystemTable]
  mov rax, [rax + EFI_SYSTEM_TABLE_ConOut]

  ; OutputString(this, L"Hello from EFI assembly\r\n")
  mov rdx, HelloStr
  mov rcx, rax                 ; This (ConOut)
  mov rdx, HelloStr
  call qword [rax + SIMPLE_TEXT_OUTPUT_OutputString]

  add rsp, 32
  mov eax, EFI_SUCCESS
  retn

section '.data' data readable writeable
Handle      dq 0
SystemTable dq 0

HelloStr    du 'Hello desde UEFI (ensamblador)',13,10,0

section '.reloc' fixups data discardable

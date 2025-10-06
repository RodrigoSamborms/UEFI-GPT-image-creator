
; Minimal EFI include for FASM-style examples
; Only a subset needed for Hello World example

; EFI status codes
EFIERR       = 0x8000000000000000
EFI_SUCCESS  = 0

; Offsets in EFI_SYSTEM_TABLE used in example (in bytes)
; These offsets assume pe64 layout used in example and are minimal.
EFI_SYSTEM_TABLE_ConOut = 0x48

; Offsets in SIMPLE_TEXT_OUTPUT_PROTOCOL
SIMPLE_TEXT_OUTPUT_OutputString = 0x18

; helper macros for data definition
struc dptr {
  align 8
  . dq ?
}

.386
.MODEL FLAT, STDCALL
OPTION CASEMAP:NONE

INCLUDELIB kernel32.lib
INCLUDELIB user32.lib

ExitProcess PROTO :DWORD
wsprintfA PROTO C :VARARG
MessageBoxA PROTO :DWORD, :DWORD, :DWORD, :DWORD

.DATA

VM_OPCODES_BEGIN EQU 0
    XRS_PUSH EQU 01h
    XRS_MOV  EQU 02h
    XRS_ADD  EQU 03h
    XRS_STOP EQU 04h
VM_OPCODES_END EQU 0

VM_CONTEXT STRUCT
    stack DWORD 256 dup(?) 
    memory DWORD 1024 dup(?)
    stack_ptr DWORD ?
    inst_ptr DWORD ? 
VM_CONTEXT ENDS

vm VM_CONTEXT <>

bytecode BYTE XRS_PUSH    
         BYTE 11, 0, 0, 0
         BYTE XRS_PUSH
         BYTE 13, 0, 0, 0 
         BYTE XRS_ADD
         BYTE XRS_STOP
  
msg BYTE "hellOoo: %d", 0
buff BYTE 64 dup(0)
header BYTE "O_o", 0

.CODE

vm_push PROC value:DWORD
    mov eax, vm.stack_ptr
    mov ebx, value

    lea ecx, vm.stack
    mov DWORD PTR [ecx + eax*4], ebx
    inc vm.stack_ptr         ; udpate *stack c:

    RET
vm_push ENDP

vm_pop PROC
    mov eax, vm.stack_ptr
    dec vm.stack_ptr         ; udpate *stack :3
    mov eax, vm.stack_ptr

    lea ecx, vm.stack
    mov eax, DWORD PTR [ecx + eax*4]

    RET
vm_pop ENDP

vm_execute PROC
    mov vm.inst_ptr, 0      ; init *inst
    mov vm.stack_ptr, 0     ; init *stack
    
execute_loop:
    mov esi, vm.inst_ptr
    movzx eax, BYTE PTR bytecode[esi]
    
    .IF eax == XRS_PUSH
        inc vm.inst_ptr
        mov eax, DWORD PTR bytecode[esi+1]
        invoke vm_push, eax
        add vm.inst_ptr, 4
        jmp execute_loop
        
    .ELSEIF eax == XRS_ADD
        call vm_pop          ; pop 1st number
        mov ebx, eax         ; save
        call vm_pop          ; pop 2nd number
        add eax, ebx         ; number1 + number2
        invoke vm_push, eax  ; give result >_>
        inc vm.inst_ptr
        jmp execute_loop
        
    .ELSEIF eax == XRS_STOP
        call vm_pop         
        RET                 
    .ENDIF
    
    RET
vm_execute ENDP

start:
    call vm_execute
    
    ; did it work ?_?
    invoke wsprintfA, ADDR buff, ADDR msg, eax
    invoke MessageBoxA, 0, ADDR buff, ADDR header, 0
    
    push 0
    call ExitProcess

END start


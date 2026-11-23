bits 32

; Invoke the exit callback chain before process termination.
; EAX: exit status. The second callback is invoked twice; preserve this ordering.
; TERMINATE_PROCESS is the original nonreturning call, not a source-level return.
terminate_process_chain:
    mov edx, eax
    call dword [EXIT_CALLBACK_1]
    call dword [EXIT_CALLBACK_2]
    mov eax, edx
    mov edx, eax
    call dword [EXIT_CALLBACK_2]
    call dword [EXIT_CALLBACK_3]
    mov eax, edx
    call TERMINATE_PROCESS

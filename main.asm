global _start
default rel
; use r12 for counters its a calle saved  /usr/include/x86_64-linux-gnu/asm/unistd_64.h for syscalls
; For the root you need to fork and execve /bin/su
section .data

NEWL: db 10

tv_spec:
tv_sec dq 0
tv_nsec dq 0

section .rodata

prompt: db ">: "
prompt_len: equ $ - prompt

invalid_command: db "Invalid Command", 10
invalid_command_len: equ $ - invalid_command

prompt_user: db "Enter a Username: "
prompt_userlen: equ $ - prompt_user

prompt_pass: db "Enter a Password: "
prompt_passlen: equ $ - prompt_pass

goodbye: db "Bye bye!"
goodbye_len: equ $ - goodbye

DEBUG: db "made it here!"
DEBUG_LEN: equ $ - DEBUG

clear_seq: db 27, "[2J", 27, "[H"
clear_len: equ $ - clear_seq

root_advice: db "You are now root! think before you type there is no undo"
root_advice_len: equ $ - root_advice

s_no_file: db "No such file or directory", 0
s_no_file_len: equ $ - s_no_file

s_no_perms: db "Permission denied", 0
s_no_perms_len: equ $ - s_no_perms

s_pwd_fail: db "Failed to print working directory", 0
pwd_fail_len: equ $ - s_pwd_fail

s_cd_fail: db "Failed to change directory", 0
cd_fail_len: equ $ - s_cd_fail

s_sleep_fail: db "Failed to fall asleep", 0
s_sleep_fail_len: equ $ - s_sleep_fail

s_touch_fail: db "Failed to touch", 0
s_touch_fail_len: equ $ - s_touch_fail

help_s: db "Commands: ", 0
helps_len: equ $ - help_s

s_ls_fail: db "Cannot access file or directory", 0
ls_fail_len: equ $ - s_ls_fail

s_failed_temp: db "failed", 0
s_failed_temp_len: equ $ - s_failed_temp

s_help: db "help", 0
s_quit: db "quit", 0
s_root: db "root", 0
s_clear: db "clear", 0
s_whoami: db "whoami", 0
s_cat: db "cat", 0
s_echo: db "echo", 0
s_nano: db "nano", 0
s_pwd: db "pwd", 0
s_cd: db "cd", 0
s_cd_default: db "~", 0
s_sleep: db "sleep", 0
s_exit: db "exit", 0
s_touch: db "touch", 0
s_pid: db "pid", 0
s_free_file: db "/proc/meminfo", 0
s_free: db "free", 0
s_ls: db "ls", 0
s_mkdir: db "mkdir", 0
root_file: db "/bin/su", 0
s_printenv: db "printenv", 0
s_rmdir: db "rmdir", 0
section .bss

command_buf resb 4096
command_buf_pos resq 1
cmd_buf resb 4096
cmd_buf_pos resq 1
user_buf resb 100
user_len resq 1
password_buf resb 200
file_buf resb 4096
file_temp_buf resb 4096
cwd_buf resb 4096
envp resq 1
pid_buf resb 50

section .text

_start:

    mov rdi, [rsp] ;argc
    lea rsi, [rsp + 8] ;argv
    lea rdx, [rsp+8*rdi+16] ;envp
    mov [envp], rdx ;save envp

    nop
    mov rsi, prompt_user
    mov rdx, prompt_userlen
    call print

    mov rsi, user_buf
    mov rdx, 99
    call read


    test rax, rax,
    jle _start

    mov [user_len], rax
    mov rsi, rax   ;STRIP USER NEWLINE
    mov rdi, user_buf
    call strip_newline
    dec qword [user_len] ;remove \n from user_len

    lea  rdi, [rel s_root]
    lea rsi, [rel user_buf]
    call strcmp
    cmp eax, 1
    jne shell

    mov rsi, root_advice
    mov rdx, root_advice_len ;If the user is root print
    call print

root:

    mov rax, 57 ;fork
    syscall
    test rax, rax
    js fork_failed
    jz root_child

root_parent:

    mov rax, 61
    mov rdi, rax ;child to wait for
    xor rsi, rsi
    xor rdx, rdx
    xor r10, r10
    syscall
    jmp shell

root_child:

    mov rax, 59 ;execve
    lea rdi, [root_file]    ;/bin/su
    xor edx, edx
    syscall

fork_failed:
    jmp end_program ; this only happens when execve fails or fork fails

shell:

    xor rax, rax
    call newline

    mov rsi, user_buf
    mov rdx, [user_len]
    call print

    mov rsi, prompt
    mov rdx, prompt_len
    call print



    mov rsi, command_buf
    mov rdx, 4096
    call read

    test rax, rax
    jle shell

    mov r9, rax ;bytes read for cmd_split

    mov rsi, rax   ;STRIP COMMAND NEWLINE
    mov rdi, command_buf
    call strip_newline

    call cmd_split  ;Command_buf is the command cmd_buf is the args

    lea rdi, [rel s_help]
    call strcmp_command ;HELP
    cmp eax, 1
    je help

    lea rdi, [rel s_whoami]
    call strcmp_command  ;WHOAMI
    cmp eax, 1
    je whoami

    lea rdi, [rel s_cat]
    call strcmp_command  ;CAT
    cmp eax, 1
    je cat

    lea rdi, [rel s_nano]
    call strcmp_command ;NANO
    cmp eax, 1
    je nano

    lea rdi, [rel s_echo]
    call strcmp_command ;ECHO
    cmp eax, 1
    je echo

    lea rdi, [rel s_pwd]
    call strcmp_command ;PWD
    cmp eax, 1
    je pwd

    lea rdi, [rel s_cd]
    call strcmp_command ;CD
    cmp eax, 1
    je cd

    lea rdi, [rel s_sleep]
    call strcmp_command ;SLEEP
    cmp eax, 1
    je sleep

    lea rdi, [rel s_exit]
    call strcmp_command ;EXIT
    cmp eax, 1
    je exit

    lea rdi, [rel s_touch]
    call strcmp_command ;TOUCH
    cmp eax, 1
    je touch

    lea rdi, [rel s_pid]
    call strcmp_command ;PID
    cmp eax, 1
    je pid

    lea rdi, [rel s_free]
    call strcmp_command ;FREE
    cmp eax, 1
    je free

    lea rdi, [rel s_ls]
    call strcmp_command ;LS
    cmp eax, 1
    je ls

    lea rdi, [rel s_printenv]
    call strcmp_command ;PRINTENV
    cmp eax, 1
    je printenv

    lea rdi, [rel s_mkdir]
    call strcmp_command ;MKDIR
    cmp eax, 1
    je mkdir

    lea rdi, [rel s_rmdir]
    call strcmp_command
    cmp eax, 1
    je rmdir

    ;----------EXITS AND CHECKS--------------
    lea  rdi, [rel s_quit]
    lea rsi, [rel command_buf]  ;EXIT
    call strcmp
    cmp eax, 1
    je quit

    lea  rdi, [rel s_clear]
    call strcmp_command   ;CLEAR
    cmp eax, 1
    je clear

    mov rsi, invalid_command
    mov rdx, invalid_command_len    ;INVALID
    call print
    jmp shell

end_program:

    mov rax, 60
    xor rdi, rdi
    syscall


;-----------------------SHELL FUNCTIONS------------------------

help:
    mov rsi, help_s
    mov rdx, helps_len
    call print
    jmp shell

quit:
    mov rsi, goodbye
    mov rdx, goodbye_len
    call print
    jmp end_program

clear:

    mov rsi, clear_seq
    mov rdx, clear_len
    call print
    jmp shell

whoami:
    mov rsi, user_buf
    mov rdx, [user_len]
    call print
    jmp shell
;---------------------------------
cat:

    lea rdi, [rel cmd_buf]
    call file_dump
    jc cat_fail
    test rax, rax
    js cat_no_perms
    jmp shell

cat_fail:

    mov rsi, s_no_file
    mov rdx, s_no_file_len
    call print
    jmp shell

cat_no_perms:

    mov rsi, s_no_perms
    mov rdx, s_no_perms_len
    call print
    jmp shell

;-------------------------------------

echo: ;r12 for counter, rbp arg1,
    xor r12, r12
    lea rbp, [cmd_buf]
    test rbp, rbp
    jz echo_done

echo_loop:

    mov bl, [rbp+r12]
    test bl, bl
    jz echo_done
    lea rsi, [rbp+r12]
    mov rdx, 1
    call print
    inc r12
    cmp bl, 10
    je echo_done
    cmp dl, '$'
    jmp echo_loop

echo_dollar:
    ;idk do this late3r
echo_done:
    jmp shell
;-------------------------------------------------------------

nano:

    lea rdi, [rel cmd_buf]
    call file_dump
    jc nano_fail
    test rax, rax
    js nano_no_perms
    mov r12, rax ;save fd

    mov rsi, [file_temp_buf]
    mov rdx, 4096
    call read

    mov rdi, r12
    mov rsi, file_temp_buf
    mov rdx, 20
    call fprintf
    test rax, rax
    js nano_fail

    jmp shell
nano_fail:
    mov rsi, s_no_file
    mov rdx, s_no_file_len
    call print
    jmp shell

nano_no_perms:
    mov rsi, s_no_perms
    mov rdx, s_no_perms_len
    call print
    jmp shell
nano_done:
    jmp shell

;---------

pwd:

   mov rax, 79  ; getcwd
   mov rdi, cwd_buf
   mov rsi, 4096
   syscall
   test rax, rax
   js pwd_fail

   mov rdx, rax
   mov rsi, cwd_buf
   call print

   jmp shell

pwd_fail:
    mov rsi, s_pwd_fail
    mov rdx, pwd_fail_len
    call print
    jmp shell
 ;----------------------

cd:
    lea rdi, [cmd_buf]
    cmp rdi, 0
    jne cd_begin
    lea rdi, [rel s_cd_default] ;doesnt work

cd_begin:
    mov rax, 80 ;__NR_chdir 80
    syscall
    test rax, rax
    jl cd_fail

cd_fail:
    mov rsi, s_cd_fail
    mov rdx, cd_fail_len
    call print
    jmp shell
;-----------------------

sleep:
    lea rsi, [rel cmd_buf]
    call atoi
    add [rel tv_spec], rax

sleep_fr:
    mov rax, 35
    lea rdi, [rel tv_sec]
    xor esi, esi
    syscall
    test rax, rax
    js sleep_fail
    mov [tv_sec], esi
    jmp shell

sleep_fail:
    mov rsi, s_sleep_fail
    mov rdx, s_sleep_fail_len
    call print
    xor esi, esi
    mov [tv_sec], esi
    jmp shell
;-------------------------------------------------------------

exit:

    lea rsi, [rel cmd_buf]
    call atoi
    mov rdi, rax
    mov rax, 231
    syscall


pid:

    mov rax, 39
    syscall
    mov rdi, rax ;pid number
    lea rsi, [pid_buf] ; buf to store pid string
    call itoa

    mov rsi, rax ;pid string is returned to rax
    call print
    jmp shell

;-----------------------------------------------------------------
free:
    lea rdi, [rel s_free_file]
    call file_dump      ;I need to parse the file later
    jmp shell           ;mabye not this looks good
;--------------------------------------------------------------

touch:

    mov rax, 257 ;openat
    mov rdi, -100
    lea rsi, [rel cmd_buf]
    mov rdx, 0o101  ;read, write, and create
    mov r10d, 0o666 ; read, write, execute
    syscall

    test rax, rax
    js touch_failed

    mov     rax, 280 ;utimensat
    mov     rdi, r12
    xor     rsi, rsi
    xor     rdx, rdx
    xor     r10d, r10d
    syscall

    test rax, rax
    js touch_failed

    ;when I try to close the file it gets stuck in an infinite loop

    jmp shell

touch_failed:
   mov rsi, s_touch_fail
   mov rdx, s_touch_fail_len
   call print
   jmp shell
;--------------------------------------------------------------

ls:

    mov rdi, [rel cmd_buf]
    cmp rdi, 0
    jne ls_begin

    mov rax, 79  ; getcwd
    mov rdi, cwd_buf
    mov rsi, 4096
    syscall
    lea rdi, [rel cwd_buf]

ls_begin:
    call fopen
    test rax, rax
    js ls_fail

    mov r12, rax ;save fd

ls_start:

    mov rax, 217 ;getdents64
    mov rdi, r12
    lea rsi, [rel file_buf]
    mov rdx, 4096
    syscall

    test rax, rax
    js ls_fail ; error
    jz ls_done ;no entries

    lea rbx, [rel file_buf] ;record
    lea r13, [rbx+rax] ; End of data
    xor rax, rax

ls_loop:
    cmp rbx, r13
    jae ls_start

    lea rdi, [rbx+19] ; d name
    call strlen
    mov rdx, rax ;save len

    lea rsi, [rbx+19]
    call print
    call newline

    movzx eax, word [rbx+16]
    add rbx, rax  ; next record
    jmp ls_loop

ls_done:
    jmp shell

ls_fail:
    mov rsi, s_ls_fail
    mov rdx, ls_fail_len
    call print
    jmp shell
;--------------------------------------------------------------

printenv:
   mov r13, [rel envp] ;strlen clobbers r12 so il use r13

printenv_loop:
    mov rsi, [r13]
    test rsi, rsi
    jz printenv_done

    mov rdi, rsi
    call strlen
    mov rdx, rax ;save len

    mov rsi, [r13] ;reload just incase
    call print
    call newline

    add r13, 8
    jmp printenv_loop

printenv_done:
    jmp shell

;-------------------------------------------------------------
mkdir:
    lea rdi, [cmd_buf]
    test rdi, rdi
    jz mkdir_no

    mov rax, 83
    mov rsi, 0o777 ;read, write, execute for everyone
    syscall
    test rax, rax
    js mkdir_fail

mkdir_no:
    mov rdi, s_no_file
    mov rsi, s_no_file_len
    call print
    jmp shell
mkdir_fail:
    mov rdi, s_failed_temp
    mov rsi, s_failed_temp_len
    call print
    jmp shell
;-------------------------------------------------------------
rmdir:
    lea rdi, [cmd_buf]
    test rdi, rdi
    jz rmdir_no

    mov rax, 84
    sycall
    test rax, rax
    js rmdir_fail

rmdir_no:
    mov rdi, s_no_file
    mov rsi, s_no_file_len
    call print
    jmp shell
rmdir_fail:
    mov rdi, s_failed_temp
    mov rsi, s_failed_temp_len
    call print
    jmp shell
;-----------------------FUNCTIONS------------------------------
print:
    mov rax, 1
    mov rdi, 1
    syscall
    ret
;--------------------------

read:
    mov rax, 0
    mov rdi, 0
    syscall
    ret
;--------------------------

newline:
    mov rax, 1
    mov rdi, 1
    mov rsi, NEWL
    mov rdx, 1
    syscall
    ret
;--------------------------

strcmp_command: ;This is only used when comparing strings for commands it saves space
    lea rsi, [rel command_buf]
    xor r8, r8

strcmp_command_loop:
    mov  cl, [rdi+r8]
    mov  dl, [rsi+r8]
    inc r8
    test dl, dl
    jz strcmp_check1
    cmp  dl, cl
    je strcmp_command_loop
    cmp dl, ' '
    je strcmp_success
    jmp strcmp_fail

strcmp:  ;returns 1[rax] if the strcmp is true. arg1[rdi] string to be compared, arg 2[rsi] is string to be compared with  .

    xor r8, r8

strcmp_loop:
    mov  cl, [rdi+r8]  ;cl is rcx make sure to return to 0
    mov  dl, [rsi+r8]
    inc r8
    test dl, dl
    jz strcmp_check1
    cmp  dl, cl
    je strcmp_loop
    jmp strcmp_fail

strcmp_check1:  ;this checks if cl is null

    test cl, cl
    je strcmp_success
    jmp strcmp_fail

strcmp_success:
    mov  eax, 1
    xor r8, r8
    ret
strcmp_fail:
    xor eax, eax
    xor r8, r8
    ret
;------------------------------------

strip_newline: ; rdi = buffer. rsi = len
    test rsi, rsi
    jle strip_done
    cmp byte [rdi + rsi - 1], 10
    jne strip_done
    mov byte [rdi + rsi - 1], 0
strip_done:
    ret
;--------------------------

f_close:
    mov eax, 3
    mov rdi, r12
    syscall
    ret

;--------------------------
clear_buf:  ; rdi is pointer to buffer, rsi is the len of the buffer
    mov rcx, rsi
    xor eax, eax
    rep stosb
;---------------------------

cmd_split:

    xor r8, r8
    xor r10, r10    ;buffer index
    lea rsi, [command_buf]
    lea rcx, [cmd_buf]

cmd_spaces: ;find spaces

    cmp r8, r9
    jae cmd_done   ;if no spaces were found
    mov dl, [rsi + r8]
    inc r8
    test dl, dl
    jz cmd_done
    cmp dl, 10
    je cmd_done
    cmp dl, ' '
    jne cmd_spaces

cmd_skip_spaces:
    cmp r8, r9
    jae cmd_done
    cmp byte [rsi + r8], ' '
    jne cmd_copy
    inc r8
    jmp cmd_skip_spaces

cmd_copy: ;copy into cmd

    cmp r8, r9
    jae cmd_done
    cmp r10, 4095
    jae cmd_done
    mov dl, [rsi+r8]
    cmp dl, 0
    je cmd_done
    cmp dl, 10
    je cmd_done ;Just incase strip_newline failed
    mov [rcx+r10], dl
    inc r8
    inc r10
    jmp cmd_copy

cmd_done:

    mov byte [rcx+r10], 0 ;Null terminate cmd
    mov [cmd_buf_pos], r10
    ret
;-------------------------------------------------------

atoi:   ;rsi is word to convert number is returned to rax
    xor eax, eax  ;number index


atoi_loop:

    movzx edx, byte [rsi]
    sub edx, 30h
    cmp edx, 9
    ja atoi_done
    imul rax, rax, 10
    add rax, rdx
    inc rsi

    jmp atoi_loop

atoi_done:
    ret ;apparently ret pops the top of the stack as the return adress

;----------------------------------------------------------

file_dump:  ;reads from rdi

    test rdi, rdi
    jle file_no_pass
    push r12 ;  calle saved

    mov rax, 2
    xor esi, esi
    xor edx, edx
    syscall

    cmp rax, -13    ;error number for no permisson
    je file_no_perms

    test rax, rax
    js file_fail

    mov r12, rax ;save fd

file_read_loop:

    mov eax, 0
    mov rdi, r12
    lea rsi, [rel file_buf]
    mov edx, 4096
    syscall
    test rax, rax
    jz file_done
    js file_fail

    mov rdx, rax
    mov eax, 1
    mov edi, 1
    lea rsi, [rel file_buf]
    syscall
    jmp file_read_loop


file_done:
    mov rdi, r12
    call f_close
    pop r12
    clc
    ret

file_fail:

    pop r12
    stc
    ret

file_no_perms:
    pop r12
    call f_close
    mov rax, -1
    ret

file_no_pass:
    ret
;-------------------------------------
itoa: ;rdi = value, rsi = buf 20 bytes max, rax = output rdx = len

    lea rcx, [rsi+20] ;start at the end
    mov byte [rcx], 0 ;null termintate
    mov rax, rdi
    mov r8, 10 ;for division

itoa_loop:

    xor edx, edx
    div r8
    add dl, '0'
    dec rcx
    mov [rcx], dl ;store right to left
    test rax, rax
    jnz itoa_loop

itoa_done:
    mov rax, rcx
    lea rdx, [rsi+20]
    sub rdx, rcx ;len = end - start
    ret
;-------------------------------
fopen:
    mov rax, 2
    xor esi, esi
    xor edx, edx
    syscall

    cmp rax, -13    ;error number for no permisson
    je fopen_no_perms

    test rax, rax
    js file_open_fail

    ret

file_open_fail:
    ;print fopen fail
    mov rax, -1
    ret

fopen_no_perms:
;print
    mov rax, -2
    ret
;-----------------------------------

fprintf: ;rdi is file descripter rsi is pointer to buf rdx is number of btes

    mov rax, 1
    syscall             ;later u need to make it formated
    ret

strlen: ;rdi is string, returns len in rax, end of string is NULL

    xor r12, r12

strlen_loop:

    mov dl, byte [r12+rdi]
    test dl, dl
    jle strlen_end
    inc r12
    jmp strlen_loop

strlen_end:
    mov rax, r12
    ret

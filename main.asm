%define SYS_FORK 57
%define SYS_EXECVE 59
%define SYS_WAIT4 61
global _start
default rel
section .data
NEWL: db 10

tv_spec:
tv_sec dq 0
tv_nsec dq 0

tv_uptime:
sec dq 0
nsec dq 0

s_space: db 32

run_argv: dq 0

history_pos: dq 0
history_index: dq 0

cmd_table: ;dispatch table
dq s_help, help
dq s_quit, quit
dq s_clear, clear
dq s_whoami, whoami
dq s_cat, cat
dq s_echo, echo
dq s_nano, nano
dq s_pwd, pwd
dq s_cd, cd
dq s_sleep, sleep
dq s_exit, exit
dq s_touch, touch
dq s_pid, pid
dq s_free, free
dq s_ls, ls
dq s_mkdir, mkdir
dq s_printenv, printenv
dq s_rmdir, rmdir
dq s_rm, rm
dq s_uptime, uptime
dq s_date, date
dq s_history, history
dq s_mv, mv
dq s_run, run
dq s_kill, kill
dq s_chmod, chmod
dq 0, 0

section .rodata

prompt: db ":%s$ ", 0

invalid_command: db "bash: %s: command not found", 0

prompt_user: db "Enter a Username: ", 0

goodbye: db "Bye bye!"
goodbye_len: equ $ - goodbye

clear_seq: db 27, "[2J", 27, "[H"
clear_len: equ $ - clear_seq

root_advice: db "You are now root! think before you type there is no undo\n", 0

s_no_file: db "Bash: %s: No such file or directory", 0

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

help_s: db "\nCommands\n"
db"   help      show this help\n"
db"   whoami    print current user\n"
db"   clear     clear the screen\n"
db"   pwd       print working directory\n"
db"   cd        change directory\n"
db"   ls        list directory contents\n"
db"   mkdir     create a directory\n"
db"   rmdir     remove an empty directory\n"
db"   touch     create an empty file\n"
db"   rm        remove a file\n"
db"   mv        move a file\n"
db"   chmod     change file permissions\n"
db"   cat       print file contents\n"
db"   echo      print arguments\n"
db"   nano      edit a file\n"
db"   run       execute a binary\n"
db"   kill      send a signal to a process\n"
db"   pid       print the shell's PID\n"
db"   sleep     sleep\n"
db"   free      show memory usage\n"
db"   uptime    show system uptime\n"
db"   date      show current date/time\n"
db"   printenv  print environment variables\n"
db"   history   show command history\n"
db"   exit      exit the shell\n"
db"   quit      exit the shell\n", 0

history_write: db "[%d] %s\n", 0

s_ls_fail: db "Cannot access file or directory", 0
ls_fail_len: equ $ - s_ls_fail

mv_format: db "mv [old_path] [new_path]", 0

s_kill_format: db "kill <pid> <sig_num>", 0

s_error: db "error %d", 0

s_kill_success: db "kill success", 0

s_chmod_format: db "chmod <mode> <file>", 0

s_uptime_format: db "Uptime %d:%d:%d", 0

week:
db "Sun", 0
db "Mon", 0
db "Tue", 0
db "Wed", 0
db "Thu", 0
db "Fri", 0
db "Sat", 0

month:
db "Mar", 0
db "Apr", 0
db "May", 0
db "Jun", 0
db "Jul", 0
db "Aug", 0
db "Sep", 0
db "Oct", 0
db "Nov", 0
db "Dec", 0
db "Jan", 0
db "Feb", 0

date_time: db "%d:%d:%d ", 0

date_etc: db "%s %s %s %d", 0

date_year: db " %d", 0

date_pm: db "PM", 0
date_am: db "AM", 0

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
s_cd_default: db "/home", 0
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
s_rm: db "rm", 0
s_uptime: db "uptime", 0
s_date: db "date", 0
s_history: db "history", 0
s_mv: db "mv", 0
s_run: db "run", 0 ;used for executing binarys
s_kill: db "kill", 0
s_chmod: db "chmod", 0

section .bss
command_buf resb 100
command_buf_pos resq 1
cmd_buf resb 500
cmd_buf_pos resq 1
user_buf resb 100
user_len resq 1
password_buf resb 200
file_buf resb 4096
file_temp_buf resb 4096
cwd_buf resb 100
envp resq 1
sysinfo resb 4096
printf_buf resb 4096
history_buf resb 4096
history_print_buf resb 40
chmod_buf resb 100
echo_dollar_buf resb 25
echo_buf resb 50

section .text

_start:

    mov rdi, [rsp] ;argc
    lea rsi, [rsp + 8] ;argv
    lea rdx, [rsp+8*rdi+16] ;envp
    mov [envp], rdx ;save envp

    nop
    lea rdi, prompt_user
    lea rcx, [s_mkdir]
    call printf

    mov rsi, user_buf
    mov rdx, 99
    call read

    test rax, rax
    jle _start

    mov [user_len], rax
    mov rsi, rax   ;strip user newline
    mov rdi, user_buf
    call strip_newline
    dec qword [user_len] ;remove \n from user_len

    lea  rdi, [rel s_root]
    lea rsi, [rel user_buf]
    call strcmp
    cmp eax, 1
    jne shell

    lea rdi, [root_advice]
    call printf


root:

    mov rax, SYS_FORK
    syscall
    test rax, rax
    js fork_failed
    jz root_child

root_parent:

    mov rax, SYS_WAIT4
    mov rdi, r12 ;child to wait for
    xor rsi, rsi
    xor rdx, rdx
    xor r10d, r10d
    syscall
    jmp shell

root_child:

    mov rax, SYS_EXECVE
    lea rdi, [root_file]
    xor edx, edx
    xor rsi, rsi
    syscall

fork_failed:
    jmp end_program ; this only happens when execve fails or fork fails

shell:

    xor rax, rax
    call newline

    mov rax, 79  ;save cwd for printf
    mov rdi, cwd_buf
    mov rsi, 4096
    syscall

    mov rsi, user_buf
    mov rdx, [user_len]
    call print

    lea rdi, prompt
    lea rcx, cwd_buf
    call printf

    mov rsi, command_buf
    mov rdx, 4096
    call read

    test rax, rax
    jle shell
    push rax

    call save_history

    pop r9 ;bytes read for cmd_split

    mov rsi, r9   ;strip command newline
    mov rdi, command_buf
    call strip_newline

    call cmd_split  ;Command_buf is the command cmd_buf is the args

    lea rdi, [rel cmd_table] ;load dispatch table

cmd_next: ;check for each command

    mov rbx, [rdi]
    test rbx, rbx
    jz cmd_not_found
    call strcmp_command
    cmp eax, 1
    je cmd_found
    add rdi, 16 ;next entry
    jmp cmd_next

cmd_found:
    jmp qword [rdi+8] ;jump to the matching command

cmd_not_found:
    mov rdi, invalid_command
    lea rcx, command_buf
    call printf
    jmp shell

end_program:
    mov rax, 60
    xor rdi, rdi
    syscall

;-----------------------SHELL FUNCTIONS------------------------

help:
    lea rdi, help_s
    call printf
    jmp shell

quit:
    lea rsi, goodbye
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

    lea rdi, s_no_file
    call printf
    jmp shell

cat_no_perms:
    lea rdi, s_no_perms
    call printf
    jmp shell

;-------------------------------------

echo:
    xor r12, r12
    lea r15, [cmd_buf]
    test rcx, rcx
    jz echo_done

echo_loop:

    mov bl, [r15+r12]
    test bl, bl
    jz echo_done
    lea rsi, [r15+r12]
    mov rdx, 1
    call print
    inc r12
    cmp bl, 10
    je echo_done
    jmp echo_loop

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
    mov rdi, s_no_file
    call printf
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
    mov al, byte[rdi+0]
    test al, al
    jnz cd_begin
    lea rdi, [rel s_cd_default]

cd_begin:

    mov rax, 80 ;__NR_chdir 80
    syscall
    test rax, rax
    js cd_fail
    jmp shell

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
    call itoa

    mov rsi, rax ;pid string is returned to rax
    call print
    jmp shell

;-----------------------------------------------------------------
free:
    lea rdi, [rel s_free_file]
    call file_dump      ;I need to parse the file later
    jmp shell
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

    lea rdi, [rel cmd_buf]
    mov al, byte[rdi+0]
    test al, al
    jnz ls_begin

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
    jz ls_done ;no entries
    js ls_fail ;error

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

    mov rax, 83
    mov rsi, 0o777 ;read, write, execute for everyone
    syscall
    test rax, rax
    js mkdir_fail
    jmp shell
mkdir_fail:
    lea rdi, s_error
    mov rcx, rax
    call printf
    jmp shell
;-------------------------------------------------------------
rmdir:
    lea rdi, [cmd_buf]
    mov al, byte[rdi+0]
    test al, al
    jz rmdir_no

    mov rax, 84
    syscall
    test rax, rax
    js rmdir_fail
    jmp shell

rmdir_no:
    lea rdi, s_no_file
    call printf
    jmp shell
rmdir_fail:
    lea rdi, s_error
    mov rcx, rax
    call printf
    jmp shell
;-------------------------------------------------------------

rm:
    lea rdi, [rel cmd_buf]
    test rdi, rdi
    jz rm_no

    mov rax, 87
    syscall
    test rax, rax
    js rm_fail
    jmp rm_done

rm_no:
    lea rdi, s_no_file
    call printf
    jmp shell

rm_fail:
    lea rdi, s_error
    mov rcx, rax
    call printf
    jmp shell

rm_done:
    jmp shell
;-------------------------------------------------------------

uptime:
    mov rax, 228 ;clock_gettime
    mov rdi, 7 ;time since boot
    lea rsi, [rel tv_uptime]
    syscall
    test rax, rax
    js uptime_failed

    xor rdx, rdx
    mov rax, [rel tv_uptime]
    mov r12, 3600
    div r12
    mov rcx, rax ;hours
    mov r13, rdx ;keep remainder

    xor rdx, rdx
    mov rax, r13
    mov r12, 60
    div r12
    mov rbp, rax ;minute into hour
    mov r8, rdx ;seconds into minute

    lea rdi, [s_uptime_format]
    call printf

uptime_done:
    xor rax, rax
    mov [tv_uptime], rax
    jmp shell

uptime_failed:
    jmp shell
;-------------------------------------------------------------
date: ;epoch jan 1 1970 midnight

    mov rax, 201
    xor rdi, rdi
    syscall
    mov r13, rax ;save epoch

    xor rdx, rdx ;get the year
    mov r12, 86400
    div r12  ;remainder goes in rdx
    mov r14, rdx ;save seconds into the day
    mov r15, rax ;save days since epoch
    xor rdx, rdx
    mov r12, 365
    div r12
    mov r12, 1970
    add rax, r12
    push rax

    xor rdx, rdx ;hours into day
    mov r12, 3600
    mov rax, r14
    div r12
    mov rcx, rax

    xor rdx, rdx ;minute into day
    mov r12, 3600
    mov rax, r14
    div r12
    mov rax, rdx
    xor rdx, rdx
    mov r12, 60
    div r12
    mov rbp, rax

    xor rdx, rdx ;seconds into minute
    mov r12, 60
    mov rax, r14
    div r12
    mov r8, rdx

    lea rdi, [date_time]
    call printf

    cmp rcx, 12
    jl AM
PM:
    lea rcx, [date_pm]
    jmp date_continue
AM:
    lea rcx, [date_am]
date_continue:

    xor rdx, rdx ;weekday 0 is sunday
    mov r12, 4
    mov r11, r15
    add r11, r12
    mov r12, 7
    mov rax, r11
    div r12
    lea rdi, [week]
    lea rbp, [rdi+rdx]

    xor rdx, rdx ;month 0 is march
    mov r12, 671
    mov r11, r15
    add r11, r12 ;r11 = z
    mov r12, 1461
    mov rax, r11
    div r12
    mov r10, rdx ;r
    xor rdx, rdx
    mov r12, 1460
    mov rax, r10
    div r12
    mov r9, rax ;r/1460
    xor rdx, rdx
    mov r8, r10
    sub r8, r9
    mov r12, 365
    mov rax, r8
    div r12
    mov r11, rax ;year within the block [0, 3]
    xor rdx, rdx
    mov r12, 365
    mov rax, r11
    mul r12
    mov r14, r10
    sub r14, rax ;day of the year march based
    mov rax, r14
    mov r12, 5
    mul r12
    add rax, 2
    mov r12, 153
    div r12
    mov r13, rax ; save month
    imul rax, r13, 4
    lea rdi, [month]
    lea r8, [rdi+rax]

    xor rdx, rdx ;day of the month
    mov rax, 153
    mul r13
    add rax, 2
    xor edx, edx
    mov r12, 5
    div r12
    mov rdi, r14
    sub rdi, rax
    inc rdi
    mov r9, rdi

    lea rdi, [date_etc]
    call printf ;works till here

    lea rdi, [date_year]
    pop rcx
    call printf ;for year

    jmp shell
;--------------------------------------------------------------
history:
    xor r14, r14
history_1:
    lea rcx, history_buf
    lea r13, history_print_buf
    xor r9, r9
history_loop:
    mov dl, byte [rcx+r14]
    cmp dl, ' '
    je history_print
    test dl, dl
    je shell
    mov byte[r13+r9], dl
    inc r9
    inc r14
    jmp history_loop
history_print:
    lea rdi, history_write
    lea rbp, history_print_buf
    mov rcx, [history_index]
    call printf
    mov r8, [history_index]
    inc r8
    mov [history_index], r8
    inc r14
    jmp history_1
;-------------------------------------------------------------

mv:
    lea rdi, [cmd_buf]
    xor r12, r12
    xor r9, r9
    xor rsi, rsi
mv_split: ;split old path and new path

    mov al, byte[rdi+r12]
    cmp al, ' '
    je mv_loop
    test al, al
    jz mv_incorrect_format
    inc r12
    jmp mv_split

mv_loop: ;push new path to rsi
    inc r12
    mov al, byte[rdi+r12]
    test al, al
    jz mv_commit
    cmp al, 10
    je mv_commit
    mov byte[rsi+r9], al
    inc r9
    jmp mv_loop

mv_commit:
    mov rax, 82 ;sys_rename
    syscall
    test rax, rax
    js mv_incorrect_format

mv_incorrect_format:
    lea rdi, [mv_format]
    call printf
    jmp shell
;------------------------------------------

run:
    lea rdi, [cmd_buf]
    test rdi, rdi
    jz run_fail
    mov rax, SYS_FORK
    syscall
    test rax, rax
    js run_fail
    jz run_child

run_parent:

    mov rdi, r12
    mov rax, SYS_WAIT4
    xor rsi, rsi
    xor rdx, rdx
    xor r10d, r10d
    syscall
    jmp shell

run_child:
    mov rax, SYS_EXECVE
    xor edx, edx
    lea rsi, [run_argv]
    lea rdi, [cmd_buf]
    syscall
    jmp end_program

run_fail:
    lea rdi, s_no_file
    lea rcx, [cmd_buf]
    call printf
    jmp shell

;---------------------------------------

kill: ;format  kill <pid> <sig_number>
   lea rdi, [cmd_buf]
   xor r12, r12
   xor r9, r9
kill_pid:

   mov al, byte [rdi+r12]
   test al, al
   jz kill_format
   cmp al, ' '
   je kill_conversion
   mov byte [rsi+r9], al
   inc r12
   inc r9
   jmp kill_pid

kill_conversion:

   mov byte [rsi+r9], 0 ;null terminate
   push rdi
   push rsi
   push r12
   call atoi
   mov r15, rax ;save pid
   pop r12
   pop rsi
   pop rdi
   xor r9, r9
   jmp kill_number

kill_number:
    inc r12
    mov al, byte [rdi+r12]
    test al, al
    jz kill_convert2
    cmp al, 10
    je kill_convert2
    mov byte [rsi+r9], al
    inc r9
    jmp kill_number

kill_convert2:
    mov byte [rsi+r9], 0
    push rdi
    push r12
    call atoi
    mov r14, rax ;save kill number
    pop r12
    pop rdi
    jmp kill_final

kill_final:

    mov rax, 62 ;sys kill
    mov rdi, r15
    mov rsi, r14
    syscall
    test rax, rax
    mov rcx, rax
    js kill_err
    jmp kill_success

kill_format:
    lea rdi, s_kill_format
    call printf
    jmp shell
kill_err:
    lea rdi, s_error
    call printf
    jmp shell
kill_success:
    lea rdi, s_kill_success
    call printf
    jmp shell
;------------------------------------------------------------
chmod: ;for now it only accepts +
    lea rdi, [cmd_buf]
    xor r12, r12
    xor r9, r9
    lea r11, [chmod_buf] ;for the file to chmod

chmod_mode:
    mov al, byte[rdi+r12]
    test al, al
    jz chmod_format
    cmp al, '+'
    je chmod_convert_mode
chmod_convert_mode:

    inc r12
    mov al, byte[rdi+r12]
    inc r12
    cmp al, 'x'
    jne chmod_w
    mov rsi, 0o400
    jmp chmod_file
chmod_w:
    cmp al, 'w'
    jne chmod_r
    mov rsi, 0o200
    jmp chmod_file
chmod_r:
    cmp al, 'r'
    jne chmod_format
    mov rsi, 0o100
    jmp chmod_file

chmod_file:
    inc r12
    mov al, byte[rdi+r12]
    test al, al
    jz chmod_final
    cmp al, 10
    je chmod_final
    mov byte[r11+r9], al
    inc r9
    jmp chmod_file

chmod_final:
    mov byte[r11+r9], 0
    mov rax, 90 ;sys chmod
    mov rdi, r11 ;file null terminated
    syscall
    test rax, rax
    mov rcx, rax
    js chmod_err
    jmp shell
chmod_format:
    lea rdi, s_chmod_format
    call printf
    jmp shell

chmod_err:
    lea rdi, s_error
    call printf
    jmp shell
;-------------------------------------------------------------



;-----------------------FUNCTIONS------------------------------
print:
    mov rax, 1
    mov rdi, 1
    syscall
    ret
;--------------------------

read:
    xor rax, rax
    xor rdi, rdi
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

print_space: ;temp
    mov rax, 1
    mov rdi, 1
    lea rsi, [s_space]
    mov rdx, 1
    syscall
    ret
;--------------------------


strcmp_command: ;This is only used for commands
    lea rsi, [rel command_buf]
    xor r8, r8

strcmp_command_loop:
    mov  cl, [rbx+r8]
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
    je cmd_done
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
    ret

;----------------------------------------------------------

file_dump:  ;reads from rdi

    test rdi, rdi
    jle file_no_pass
    push r12 ;  calle saved

    mov rax, 2
    xor esi, esi
    xor edx, edx
    syscall

    cmp rax, -13  ;error number for no permisson
    je file_no_perms

    test rax, rax
    js file_fail

    mov r12, rax ;save fd

file_read_loop:

    xor eax, eax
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
    xor r9, r9 ;for negative numbers

    test rax, rax
    jns itoa_loop ;if its not a negative number
    neg rax ;change it to positive
    mov r9, 1 ;negative flag

itoa_loop:

    xor edx, edx
    div r8
    add dl, '0'
    dec rcx
    mov [rcx], dl ;store right to left
    test rax, rax
    jnz itoa_loop

    test r9, r9
    jz itoa_done
    dec rcx
    mov byte[rcx], '-' ;add the - to the ascii number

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

    mov rax, -1
    ret

fopen_no_perms:

    mov rax, -2
    ret
;-----------------------------------

fprintf: ;rdi is file descripter rsi is pointer to buf rdx is number of btes

    mov rax, 1
    syscall
    ret
;----------------------------------------------------------------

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
;------------------------------------------------------------------

printf: ;takes rdi,  rcx arg1, rbp arg 2, r8 arg 3, r9 arg4
    push rbp
    push r12
    push r13
    push r14
    push r15
    xor r12, r12 ;for string loop
    xor r13, r13 ;for handlers
    xor r14, r14 ;for arg counter
    xor r15, r15 ;for % handlers
    lea rsi, [printf_buf]
printf_loop:
    mov al, byte [rdi+r12]
    test al, al
    jz printf_done
    cmp al, '%'
    je printf_percent_handler
    cmp al, '\'
    je printf_backslash_handler
    mov byte [rsi+r13], al ;move to print buffer
    inc r12
    inc r13
    jmp printf_loop

printf_percent_handler:
    mov al, byte [rdi+r12+1] ;char after %
    cmp al, 's' ;string
    je printf_string_handler
    cmp al, 'd' ;number
    je printf_number_handler
    xor r13, r13
    jmp printf_loop

printf_number_handler:
    inc r12
    xor r15, r15
    mov al, byte[rdi+r12]
    cmp al, 'd'
    jne printf_loop
    inc r14
    inc r12

    push r8
    push r9
    push rcx
    push rdi
    push rsi
    push r14

    cmp r14, 4
    jg printf_done
    je number_r9
    cmp r14, 3
    je number_r8
    cmp r14, 2
    je number_rbp
    cmp r14, 1
    je number_rcx
    jmp printf_done ;error

number_rcx:
    mov rdi, rcx
    call itoa

    pop r14
    pop rsi
    pop rdi
    pop rcx
    pop r9
    pop r8

    jmp printf_number_handler_loop

number_rbp:
    mov rdi, rbp
    call itoa

    pop r14
    pop rsi
    pop rdi
    pop rcx
    pop r9
    pop r8

    jmp printf_number_handler_loop

number_r8:
    mov rdi, r8
    call itoa

    pop r14
    pop rsi
    pop rdi
    pop rcx
    pop r9
    pop r8

    jmp printf_number_handler_loop

number_r9:
    mov rdi, r9
    call itoa

    pop r14
    pop rsi
    pop rdi
    pop rcx
    pop r9
    pop r8

    jmp printf_number_handler_loop

printf_number_handler_loop:
    mov r10b, byte[rax+r15]
    cmp r15, rdx
    jg printf_loop
    mov byte[rsi+r13], r10b
    inc r13
    inc r15
    jmp printf_number_handler_loop

printf_string_handler:

    inc r12
    xor r15, r15
    mov al, byte[rdi+r12]
    cmp al, 's'
    jne printf_loop
    inc r12
    inc r14
    cmp r14, 4
    je printf_R9_string_handler_loop
    cmp r14, 3
    je printf_R8_string_handler_loop
    cmp r14, 2
    je printf_RBP_string_handler_loop
    cmp r14, 1
    je printf_RCX_string_handler_loop
    jmp printf_done ;error

printf_RCX_string_handler_loop:
    mov al, byte[rcx+r15]
    test al, al
    jz printf_loop
    mov byte[rsi+r13], al
    inc r13
    inc r15
    jmp printf_RCX_string_handler_loop


printf_RBP_string_handler_loop:
    mov al, byte[rbp+r15]
    test al, al
    jz printf_loop
    mov byte[rsi+r13], al
    inc r13
    inc r15
    jmp printf_RBP_string_handler_loop


printf_R8_string_handler_loop:
    mov al, byte[r8+r15]
    test al, al
    jz printf_loop
    mov byte[rsi+r13], al
    inc r13
    inc r15
    jmp printf_R8_string_handler_loop

printf_R9_string_handler_loop:
    mov al, byte[r9+r15]
    test al, al
    jz printf_loop
    mov byte[rsi+r13], al
    inc r13
    inc r15
    jmp printf_RBP_string_handler_loop

printf_backslash_handler:
    inc r12
    mov dl, byte[rdi+r12]
    test dl, dl
    je printf_done
    cmp dl, 'n'
    jne printf_loop
    mov byte[rsi+r13], 10
    inc r13
    inc r12
    jmp printf_loop

printf_done:
    lea rsi, [rel printf_buf]
    mov rdx, r13
    call print
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    xor r10, r10
    ret

printf_fail:
    ret
;-------------------------------------------------------------

save_history:
    lea rdi, [command_buf]
    lea rcx, [history_buf]
    xor r12, r12
    mov r9, [history_pos]
save_history_loop:
    mov al, byte[rdi+r12]
    test al, al
    je save_history_done
    cmp al, 10
    je save_history_done
    inc r12
    mov byte [rcx+r9], al
    inc r9
    jmp save_history_loop
save_history_done:
    mov byte [rcx+r9], ' '
    inc r9
    mov [history_pos], r9
    ret
;---------------------------------------------------------------

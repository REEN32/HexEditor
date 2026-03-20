.model small
.stack 100h

.data
    row db 0
    col db 0
    filename db 128 dup(0) 
    default_filename db 'data.bin', 0
    msg_error db 0Ah, 0Dh, 'file create error$'
    open_error_msg db 0Ah, 0Dh, 'Open file error$'
    read_error_msg db 0Ah, 0Dh, 'Read file error$'
    write_error_msg db 0Ah, 0Dh, 'Write file error$'
    next_line db 0Ah, 0Dh, '$'
    handle dw ?
    buf db 30720 dup(?)         
    buf_add_row dw 0      
    data_file db 'wats up niga, its my block houmi$'
    hex_arr db "0123456789ABCDEF$"
    
    file_size_low dw 0
    file_size_high dw 0
    current_pos_low dw 0
    current_pos_high dw 0
    bytes_read dw 0
.code 

print MACRO text
    push ax
    push dx
    
    mov ah, 09h
    mov dx, offset text
    int 21h
    
    pop dx
    pop ax    
print endm

print_char MACRO char
    push ax
    push dx
    push si
    
    mov ah, 02h
    mov dl, char
    int 21h
    
    pop si
    pop dx
    pop ax
print_char ENDM

inc_col PROC
    cmp col, 1 
    je ret_inc
    push ax
    push bx
    push cx
    push dx
    mov cl, col
    sub cl, 2
    mov ah, 0
    mov al, cl
    mov bx, 3 
    mov dx, 0
    div bx
    cmp dx, 0
    jne skip_inc
    inc col
skip_inc:
    pop dx
    pop cx
    pop bx
    pop ax
ret_inc:
    ret
inc_col ENDP 

dec_col PROC
    cmp col, 0 
    je ret_dec
    push ax
    push bx
    push cx
    push dx
    mov cl, col
    sub cl, 2 
    mov ah, 0
    mov al, cl
    mov bx, 3
    mov dx, 0
    div bx
    cmp dx, 0
    jne skip_dec
    dec col
skip_dec:
    pop dx
    pop cx
    pop bx
    pop ax
ret_dec:
    ret
dec_col ENDP

char_to_hex PROC
    push ax
    push bx
    push cx
    push dx
    push si
    push di 
    push bp
    
    mov ah, 02h
    mov bh, 0
    mov dh, 0
    mov dl, 0
    int 10h
    
    mov bp, 0      
    mov cx, 24
    
    mov di, offset buf
    add di, word ptr buf_add_row
    
    mov ax, 0 
next_line_loop:
    push cx 
      
    push di
    
    mov cx, 16
next_char_loop:    
    mov ax, 0
    mov al, [di]
    
    mov dl, 16
    div dl
    push ax 
    mov ah, 0
    mov si, ax
    mov dl, [hex_arr + si]
    print_char dl 
    pop ax
    mov al, ah
    mov ah, 0
    mov si, ax
    mov dl, [hex_arr + si]  
    print_char dl 
    
    inc di
    print_char ' '
    loop next_char_loop 
           
    pop di
       
    print_char 9 
    
    push di
    push si
    push dx  
    mov cx, 16  
loop_askii: 
    mov dl, [di]
    
    cmp dl, 00h    
    jne not_00h
    mov dl, 46
    jmp correcr_char
not_00h:
    cmp dl, 20h
    jne not_20h
    mov dl, 46 
    jmp correcr_char
not_20h:  
    cmp dl, 0Ah
    jne not_0Ah
    mov dl, 46
    jmp correcr_char
not_0Ah: 
    cmp dl, 0Dh
    jne not_0Dh
    mov dl, 46
    jmp correcr_char
not_0Dh:  
    cmp dl, 09h
    jne not_09h
    mov dl, 46
    jmp correcr_char
not_09h:    
    cmp dl, 07h
    jne not_07h
    mov dl, 46
    jmp correcr_char
not_07h:
    cmp dl, 08h
    jne not_08h
    mov dl, 46
    jmp correcr_char
not_08h:

correcr_char:
    print_char dl
    inc di
    loop loop_askii
    
    pop dx
    pop si
    pop di
    
    add di, 16
    
    pop cx 
       
    print next_line
    loop next_line_loop
    
    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax 
    
    mov ah, 02h
    mov bh, 0
    mov dh, row
    mov dl, col
    int 10h
   
    ret 
char_to_hex ENDP

change_char PROC  
    push ax
    push bx 
    push cx
    push si
    push dx 
    push bp
    push di
    push es
    
    mov ah, 0
    mov bp, ax
                   
    mov ax, 0 
    mov dx, 0
    mov al, col 
    mov bx, 3
    div bx 
    mov si, ax
    push dx
    mov al, row
    mov bx, 16
    mul bx
    add si, ax
    
    pop dx
    add si, word ptr buf_add_row    
    push si
    push dx
    sub si, word ptr buf_add_row
    
    cmp bp, '9'
    jbe is_num_bp
    cmp bp, 'F'
    jbe is_let_bp
is_num_bp:
    sub bp, '0'
    jmp skip_bp
is_let_bp:
    sub bp, '7'  
skip_bp:
    
    pop dx
    mov ax, bp
    cmp dx, 0 
    push dx
    jne skip_need_mul_hex   
    mov dx, 0  
    mov bx, 16
    mul bx
skip_need_mul_hex:    
    mov bp, ax
        
    mov cx, 0
    mov ah, 0
    mov al, col
    mov bx, 2
    mul bx
    add cx, ax
    mov ah, 0
    mov al, row
    mov bx, 160
    mul bx
    add cx, ax 
      
    pop dx    
     
    mov di, cx          
    cmp dx, 0
    jne first_tet
    add di, 4  
first_tet:
    sub di, 2 
    push es 
    mov ax, 0B800h
    mov es, ax  
    mov ax, 0
    mov al, byte ptr es:di  
    pop es 
    mov ah, 0
    
    cmp al, '9'
    jbe is_num_al
    cmp al, 'F'
    jbe is_let_al
is_num_al:
    sub al, '0'
    jmp skip_al
is_let_al:
    sub al, '7'  
skip_al:
    cmp dx, 0
    je skip_mul_es
    mov bx, 16
    mul bx 
skip_mul_es:  
    add bp, ax 
    
    mov bx, bp
    
    pop si
    mov [buf + si], bl
    sub si, word ptr buf_add_row
    
    push ax 
    push bx
    add si, 56
    mov ax, 0
    mov al, row
    mov bx, 16
    mul bx
    sub si, ax
    mov bx, si
      
    mov dl, bl
    
    pop bx
    pop ax
      
    mov ah, 02h
    mov bh, 0
    mov dh, row
    int 10h  
    
    cmp bl, 00h
    jne skip_change_to_dot
    mov bl, '.'
skip_change_to_dot: 
      
    mov al, bl
    mov ah, 0Ah
    mov bh, 0 
    mov cx, 1
    int 10h
     
    mov ah, 02h
    mov bh, 0
    mov dh, row
    mov dl, col
    int 10h
    
    pop es
    pop di
    pop bp
    pop dx
    pop si
    pop cx
    pop bx
    pop ax
    ret
change_char ENDP

get_command_line PROC
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es
    push ds
    
    mov ah, 62h
    int 21h
    mov es, bx          
    
    mov cl, es:[80h]    
    cmp cl, 0
    je no_parameters   
    
    mov si, 81h      
    mov di, offset filename
    
skip_spaces:
    mov al, es:[si]
    cmp al, ' '
    jne start_copy
    inc si
    loop skip_spaces
    jmp no_parameters   

start_copy:
  
copy_filename:
    mov al, es:[si]
    cmp al, 0Dh      
    je end_copy
    cmp al, ' '         
    je end_copy
    mov [di], al
    inc di
    inc si
    loop copy_filename

end_copy:
    mov byte ptr [di], 0
    jmp parameters_ok

no_parameters:
    mov si, offset default_filename
    mov di, offset filename
    call str_copy

parameters_ok:
    pop ds
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
get_command_line ENDP

str_copy PROC
    push ax
    push si
    push di
copy_loop:
    mov al, [si]
    mov [di], al
    inc si
    inc di
    cmp al, 0
    jne copy_loop
    pop di
    pop si
    pop ax
    ret
str_copy ENDP


get_file_size PROC
    push ax
    push bx
    push cx
    push dx
    
    mov ah, 42h     
    mov al, 2       
    mov bx, handle
    mov cx, 0
    mov dx, 0
    int 21h
    jc get_size_error
    
    mov file_size_low, ax
    mov file_size_high, dx
    
    mov ah, 42h
    mov al, 0
    mov bx, handle
    mov cx, 0
    mov dx, 0
    int 21h
    jc get_size_error
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret
    
get_size_error:
    print read_error_msg
    mov ah, 4Ch
    int 21h
get_file_size ENDP

read_file_part PROC
    push ax
    push bx
    push cx
    push dx
    
    mov ah, 42h
    mov al, 0        
    mov bx, handle
    mov cx, current_pos_high
    mov dx, current_pos_low
    int 21h
    jc read_part_error
    
    mov ah, 3Fh
    mov bx, handle
    mov cx, 30720    
    mov dx, offset buf
    int 21h
    jc read_part_error
    
    mov bytes_read, ax  
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret
    
read_part_error:
    print read_error_msg
    mov ah, 4Ch
    int 21h
read_file_part ENDP

write_file_part PROC
    push ax
    push bx
    push cx
    push dx

    mov ah, 42h
    mov al, 0        
    mov bx, handle
    mov cx, current_pos_high
    mov dx, current_pos_low
    int 21h
    jc write_part_error
    
    mov ah, 40h
    mov bx, handle
    mov cx, bytes_read
    mov dx, offset buf
    int 21h
    jc write_part_error
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret
    
write_part_error:
    print write_error_msg
    mov ah, 4Ch
    int 21h
write_file_part ENDP

start: 
    mov ax, 0600h    
    mov bh, 07h        
    mov cx, 0000h       
    mov dx, 184Fh      
    int 10h
    mov ah, 02h
    mov bh, 0
    mov dh, 0
    mov dl, 0
    int 10h
    
    mov ax, @data
    mov ds, ax 
    
    call get_command_line 
    
    mov ah, 43h
    mov al, 00h
    mov dx, offset filename  
    int 21h
    jnc has_file 
    
    mov ah, 3Ch
    mov cx, 0
    mov dx, offset filename
    int 21h
    jc create_error
    mov handle, ax 
    
    mov si, offset data_file
    mov di, offset buf       
    mov cx, 33  
    rep movsb
    
    mov current_pos_low, 0
    mov current_pos_high, 0
    mov bytes_read, 30720
    
    call write_file_part
    
    jmp file_ready
    
has_file:
    mov ah, 3Dh
    mov al, 2
    mov dx, offset filename
    int 21h 
    jc open_file_error
    mov handle, ax

    call get_file_size

    mov current_pos_low, 0
    mov current_pos_high, 0

    call read_file_part
    
file_ready:
    call char_to_hex       
           
    mov bx, handle
    mov ah, 3Eh
    int 21h    
    
enter_key:   
    mov ah, 0
    int 16h 
    
    cmp ah, 4Bh
    je left
    
    cmp ah, 48h
    je up   
    
    cmp ah, 50h
    je down
    
    cmp ah, 4Dh
    je right 
    
    cmp al, 8
    je backspace 
    
    cmp ax, 1F13h
    je ctrls
    
    cmp ax, 011Bh
    je escape
    
char_input:
    cmp al, '0'
    jb enter_key 
    cmp al, '9'
    jbe start_read
    cmp al, 'A'
    jb enter_key
    cmp al, 'F'
    jbe start_read
    jmp enter_key 
    
start_read:       
    call change_char
    mov ah, 0Ah
    mov bh, 0
    mov cx, 1
    int 10h 
    cmp col, 46
    jne not_next_row
     
    cmp row, 23
    je update_cursor 
    
    mov col, 0
    inc row 
    jmp update_cursor
not_next_row:
    inc col 
    call inc_col
    jmp update_cursor

left:
    cmp col, 0
    je check_row_valid_left
    dec col 
    jmp dec_update_cursor
check_row_valid_left:
    cmp row, 0 
    je dec_update_cursor
    mov col, 46
    dec row 
    jmp dec_update_cursor
    
up:
    cmp row, 0 
    jne not_slide_down
           
    mov ax, word ptr buf_add_row
    cmp ax, 0
    je enter_key 
    sub ax, 16
    mov word ptr buf_add_row, ax 
    mov ax, 0600h
    mov bh, 07h
    mov cx, 0000h
    mov dx, 184Fh
    int 10h
    
    mov ah, 02h
    mov bh, 0
    mov dh, 0
    mov dl, 0
    int 10h
    
    call char_to_hex
    
    jmp enter_key
not_slide_down:    
    dec row
    jmp update_cursor
    
down:
    cmp row, 23 
    jne not_slide_up 
    
    mov ax, word ptr buf_add_row
    add ax, 16
    cmp ax, 30720 - 384
    jg enter_key
    mov word ptr buf_add_row, ax 
    mov ax, 0600h
    mov bh, 07h
    mov cx, 0000h
    mov dx, 184Fh
    int 10h
    
    mov ah, 02h
    mov bh, 0
    mov dh, 0
    mov dl, 0
    int 10h
    
    call char_to_hex 
    jmp enter_key
not_slide_up:    
    inc row
    jmp update_cursor
    
right: 
    cmp col, 46
    je check_row_valid_right
    inc col 
    jmp inc_update_cursor
check_row_valid_right:            
    cmp row, 23                    
    je inc_update_cursor
    mov col, 0
    inc row 
    jmp inc_update_cursor
    
backspace: 
    mov al, '0'
    call change_char
    cmp col, 0
    je check_row_valid
    dec col
    jmp do_backspace
check_row_valid:
    cmp row, 0
    je do_backspace
    mov col, 46
    dec row
do_backspace:
    mov ah, 0Ah
    mov al, '0'
    mov bh, 0
    mov cx, 1
    int 10h
    call dec_col
    jmp update_cursor
    
ctrls:   
    mov ah, 3Dh
    mov al, 2
    mov dx, offset filename
    int 21h 
    jc open_file_error
    mov handle, ax
    
    call write_file_part
      
    mov bx, handle
    mov ah, 3Eh
    int 21h
    
    mov ah, 3Dh
    mov al, 2
    mov dx, offset filename
    int 21h 
    jc open_file_error
    mov handle, ax
    
    call read_file_part
    
    jmp enter_key 
    
escape:
    mov ah, 4Ch
    int 21h  

dec_update_cursor:
    call dec_col 
    jmp update_cursor
inc_update_cursor:
    call inc_col    
update_cursor:
    mov ah, 02h
    mov bh, 0
    mov dh, row
    mov dl, col
    int 10h
    jmp enter_key 

end_program:    
    mov bx, handle
    mov ah, 3Eh
    int 21h
    
    mov ah, 4Ch
    int 21h  
    
create_error:
    print msg_error
    jmp end_program
   
open_file_error:   
    print open_error_msg
    jmp end_program
    
read_file_error:
    print read_error_msg 
    jmp end_program  

write_file_error:
    print write_error_msg 
    jmp end_program                    
                            
end start 
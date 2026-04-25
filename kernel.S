.syntax unified @ Yedynyi syntaksys ARM/Thumb
.cpu cortex-m4 @ Tsilovyi protsesor Cortex-M4
.thumb @ Vykorystovuietsia Thumb-rezhym

.global vtable_kernel @ Robymo tablytsiu vektoriv kernel hlobalnoiu
.global __kernel_reset__ @ Robymo RESET-obrobnyk kernel hlobalnym

.type vtable_kernel, %object @ Typ symvolu yak obiekt
.type __kernel_reset__, %function @ Typ symvolu yak funktsiiu

.section .interrupt_vector @ Sektsiia tablytsi vektoriv kernel
vtable_kernel: @ Pochatok tablytsi vektoriv kernel
.word __stack_start @ Pochatkove znachennia stekovoho pokazhchyka kernel
.word __kernel_reset__ + 1 @ Adresa RESET-obrobnyka kernel z Thumb-bitom
.size vtable_kernel, .-vtable_kernel @ Rozmir tablytsi vektoriv kernel

.section .rodata @ Sektsiia konstantnykh riadkiv
kernel_msg: .asciz "kernel started" @ Povidomlennia pro start kernel
result_msg: .asciz "result in r0: " @ Pidpys pered rezultatom

.section .text @ Sektsiia vykonuvanoho kodu
__kernel_reset__: @ Tochka vkhodu kernel pislia RESET
ldr r0, =__stack_start @ Zavtazhuemo adresu vershyny steka kernel
mov sp, r0 @ Initsializuiemo stek kernel

ldr r0, =kernel_msg @ Zavtazhuemo adresu startovoho povidomlennia
bl dbgput_line @ Vyvodymo povidomlennia v konsol

mov r4, #11 @ r4 = a
mov r5, #7 @ r5 = b
mov r6, #4 @ r6 = c

add r1, r4, r5 @ r1 = a + b
lsrs r1, r1, #1 @ r1 = (a + b) / 2

mov r2, #1 @ r2 = pochatkove znachennia faktoriana
mov r3, r6 @ r3 = potochne znachennia c dlia tsyklu

fact_loop: @ Tsykl obchyslennia c!
cmp r3, #1 @ Pereviriaiemo, chy zaversheno faktoriana
ble fact_done @ Yakshcho tak, zavershujemo tsykl
mul r2, r2, r3 @ r2 = r2 * r3
subs r3, r3, #1 @ Zmenshuiuemo lichylnyk
b fact_loop @ Povtoriuiemo tsykl

fact_done: @ Faktorian obchysleno
add r0, r1, r2 @ r0 = (a + b) / 2 + c!

print_result: @ Vyvedennia tekstu i rezultatu
push {r0} @ Tymchasovo zberihaiemo rezultat
ldr r0, =result_msg @ Zavtazhuemo adresu tekstovoho pidpysu
bl dbgput @ Vyvodymo pidpys bez perekhodu na novyi riadok
pop {r0} @ Povertaemo rezultat u r0
bl dbgput_num @ Vyvodymo rezultat u shistnadtsiatkovomu formati

kernel_end: @ Kintseva mitka kernel
b kernel_end @ Pislia zavershennia roboty zalyshaiemosia u tsykli
.size __kernel_reset__, .-__kernel_reset__ @ Rozmir RESET-obrobnyka kernel

.syntax unified @ Yedynyi syntaksys ARM/Thumb
.cpu cortex-m4 @ Tsilovyi protsesor Cortex-M4
.thumb @ Vykorystovuietsia Thumb-rezhym

.global vtable @ Robymo tablytsiu vektoriv hlobalnoiu
.global __hard_reset__ @ Robymo RESET-obrobnyk hlobalnym

.type vtable, %object @ Typ symvolu yak obiekt
.type __hard_reset__, %function @ Typ symvolu yak funktsiiu

.section .interrupt_vector @ Sektsiia tablytsi vektoriv
vtable: @ Pochatok tablytsi vektoriv
.word __stack_start @ Pochatkove znachennia stekovoho pokazhchyka
.word __hard_reset__ + 1 @ Adresa RESET-obrobnyka z Thumb-bitom
.size vtable, .-vtable @ Rozmir tablytsi vektoriv

.section .rodata @ Sektsiia konstantnykh danykh
boot_msg: .asciz "bootloader started" @ Povidomlennia pro start bootloader

.section .text @ Sektsiia vykonuvanoho kodu
__hard_reset__: @ Tochka vkhodu pislia RESET
ldr r0, =__stack_start @ Zavtazhuemo adresu vershyny steka
mov sp, r0 @ Initsializuiemo stek

ldr r0, =boot_msg @ Zavtazhuemo adresu startovoho povidomlennia
bl dbgput_line @ Vyvodymo povidomlennia v konsol

bl bootload @ Peredaiemo keruvannia zavantazhuvachu

halt: @ Mitka neskinennoho tsyklu
b halt @ Zalyshaiemosia tut pislia povernennia
.size __hard_reset__, .-__hard_reset__ @ Rozmir RESET-obrobnyka

.syntax unified @ Yedynyi syntaksys ARM/Thumb
.cpu cortex-m4 @ Tsilovyi protsesor Cortex-M4
.thumb @ Vykorystovuietsia Thumb-rezhym

.global bootload @ Robymo bootloader vydymym dlia inshykh moduliv

.section .rodata @ Sektsiia konstantnykh danykh
image: .incbin "kernel.bin" @ Vbudovuiemo dviikovyi obraz kernel
end_of_image: @ Mitka pislia kintsia obrazu
boot_done_msg: .asciz "bootloader finished" @ Povidomlennia pro zavershennia kopiiuvannia

.section .text @ Sektsiia vykonuvanoho kodu
bootload: @ Pochatok kodu bootloader
ldr r5, =image @ r5 = pochatok vbudovanoho obrazu
ldr r6, =end_of_image @ r6 = kinets vbudovanoho obrazu
ldr r7, =_ram_start @ r7 = pochatok oblasti RAM dlia kernel

sub r3, r6, r5 @ r3 = rozmir obrazu v baitakh
add r7, r7, r3 @ r7 = adresa odrazu za obrazom u RAM
sub r6, r6, #4 @ r6 = adresa ostannoho slova dzherela
sub r7, r7, #4 @ r7 = adresa ostannoho slova pryznachennia

copy_loop: @ Tsykl kopiiuvannia dlia variantu 2
ldr r4, [r6], #-4 @ Chytaiemo slovo z dekrementom adresy dzherela
str r4, [r7], #-4 @ Zapysuiemo slovo z dekrementom adresy pryznachennia
cmp r6, r5 @ Pereviriaiemo, chy diishly do pochatku obrazu
bhs copy_loop @ Yakshcho ni, povtoriuiemo kopiiuvannia

ldr r0, =boot_done_msg @ Zavtazhuemo adresu povidomlennia
bl dbgput_line @ Vyvodymo povidomlennia v konsol

ldr r1, =_ram_start @ r1 = baza zavantazhenoho kernel u RAM
ldr r0, [r1] @ Zchytuemo pochatkove znachennia MSP iz tablytsi vektoriv kernel
msr msp, r0 @ Peremykaiemo stek na stek kernel

ldr r0, =0xE000ED08 @ Adresa reiestru SCB->VTOR
ldr r2, =_ram_start @ Nova baza tablytsi vektoriv
str r2, [r0] @ Pereadresovuemo VTOR na tablytsiu kernel
dsb @ Zavershennia operatsii zapysu pered perekhodom
isb @ Onovlennia konveiera komand pered perekhodom

ldr lr, =bootload_end @ Hotuiemo rezervnu adresu povernennia
add lr, lr, #1 @ Dodaiemo Thumb-bit do LR

ldr r0, [r1, #4] @ Zchytuemo adresu RESET-obrobnyka kernel
bx r0 @ Peredaiemo keruvannia zavantazhenii prohrami

bootload_end: @ Mitka na vypadok povernennia z kernel
b bootload_end @ Yakshcho kernel povernuvsia, zatsykliuemosia

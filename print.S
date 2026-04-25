.syntax unified @ Yedynyi syntaksys ARM/Thumb
.cpu cortex-m4 @ Tsilovyi protsesor Cortex-M4
.thumb @ Vykorystovuietsia Thumb-rezhym

#define SEMIHOSTING_SYS_WRITE0 #0x04 @ Kod operatsii semihosting dlia vyvedennia riadka
#define SEMIHOSTING #0xAB @ Kod vyklyku BKPT dlia semihosting

.section .data @ Sektsiia zminnykh danykh
str_hex: .asciz "0xXXXXXXXX\n" @ Bufer dlia vyvedennia chysla u hex
_newline_sym: .asciz "\n\r" @ Symvoly perekhodu na novyi riadok

.section .text @ Sektsiia vykonuvanoho kodu
.global dbgput @ Robymo funktsiiu vyvedennia riadka hlobalnoiu
.global dbgput_line @ Robymo funktsiiu vyvedennia riadka z perekhodom hlobalnoiu
.global newline @ Robymo funktsiiu perekhodu na novyi riadok hlobalnoiu
.global dbgput_num @ Robymo funktsiiu vyvedennia chysla hlobalnoiu

dbgput: @ Vyvedennia riadka bez perekhodu na novyi riadok
push {lr} @ Zberihaiemo adresu povernennia
mov r1, r0 @ r1 = adresa riadka
mov r0, SEMIHOSTING_SYS_WRITE0 @ r0 = kod operatsii semihosting
bkpt SEMIHOSTING @ Vyklykaiemo semihosting
pop {pc} @ Povertaiemosia z funktsii

dbgput_line: @ Vyvedennia riadka z perekhodom na novyi riadok
push {lr} @ Zberihaiemo adresu povernennia
mov r1, r0 @ r1 = adresa osnovnoho riadka
mov r0, SEMIHOSTING_SYS_WRITE0 @ r0 = kod operatsii semihosting
bkpt SEMIHOSTING @ Vyvodymo osnovnyi riadok
ldr r1, =_newline_sym @ r1 = adresa symvoliv novoho riadka
mov r0, SEMIHOSTING_SYS_WRITE0 @ r0 = kod operatsii semihosting
bkpt SEMIHOSTING @ Vyvodymo novyi riadok
pop {pc} @ Povertaiemosia z funktsii

newline: @ Okremyi vyvid novoho riadka
push {lr} @ Zberihaiemo adresu povernennia
ldr r1, =_newline_sym @ r1 = adresa symvoliv novoho riadka
mov r0, SEMIHOSTING_SYS_WRITE0 @ r0 = kod operatsii semihosting
bkpt SEMIHOSTING @ Vyvodymo novyi riadok
pop {pc} @ Povertaiemosia z funktsii

dbgput_num: @ Vyvedennia chysla u formati 0xXXXXXXXX
push {lr} @ Zberihaiemo adresu povernennia
mov r2, #9 @ r2 = indeks ostannioi hex-tsyfry
mov r3, #0x0F @ r3 = maska dlia vydilennia tetrady
ldr r1, =str_hex @ r1 = adresa bufera

next_digit: @ Pochatok tsyklu pobudovy riadka
push {r0} @ Zberihaiemo potochne znachennia chysla
and r0, r3 @ Vydiliaiemo molodshu tetradu
add r0, #48 @ Peretvoriuiemo 0..9 u ASCII
cmp r0, #58 @ Pereviriaiemo mezhu mizh tsyframy i literamy
blo store_digit @ Yakshcho tse tsyfra, odrazu zapysuiemo
add r0, #7 @ Koryhuemo kod dlia A..F

store_digit: @ Zapys odniiei hex-tsyfry u bufer
strb r0, [r1, r2] @ Zapysuiemo symvol u bufer
pop {r0} @ Povertaemo pochatkove chyslo
lsr r0, r0, #4 @ Zsuvaiemo chyslo na odnu tetradu vpravo
sub r2, #1 @ Perekhodymo do poperednoi pozytsii
cmp r2, #2 @ Pereviriaiemo, chy vsi tsyfry vzhe zapovneni
bge next_digit @ Yakshcho ni, povtoriuiemo tsykl

ldr r1, =str_hex @ r1 = adresa hotovoho bufera
mov r0, SEMIHOSTING_SYS_WRITE0 @ r0 = kod operatsii semihosting
bkpt SEMIHOSTING @ Vyvodymo sformovanyi riadok
pop {pc} @ Povertaiemosia z funktsii

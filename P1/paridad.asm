.data
mensaje_pedir:      .asciiz "Ingrese un numero entero positivo: "
mensaje_resultado:  .asciiz "El numero es: "
mensaje_par:        .asciiz "par\n"
mensaje_impar:      .asciiz "impar\n"
mensaje_recursivo:  .asciiz "\nVersion Recursiva\n"
mensaje_iterativo:  .asciiz "\nVersion Iterativa\n"

.text
.globl main

main:
    # Solicita un numero entero al usuario
    li   $v0, 4
    la   $a0, mensaje_pedir
    syscall

    li   $v0, 5
    syscall
    move $s0, $v0               # $s0 = n (guardar el valor para usarlo luego)

    # version recursiva
    # imprime el mensaje que indica que es recursivo
    li   $v0, 4
    la   $a0, mensaje_recursivo
    syscall

    move $a0, $s0
    jal  paridad_recursiva       # la funcion retorna 1 si es par, 0 si es impar
    move $s1, $v0               # guardar resultado recursivo

    # imprime el mensaje para el resultado  
    li   $v0, 4
    la   $a0, mensaje_resultado
    syscall

    # comparacion para ver que mensaje imprimir
    beq  $s1, $zero, impr_impar_rec
    li   $v0, 4
    la   $a0, mensaje_par
    syscall
    j    fin_rec
impr_impar_rec:
    li   $v0, 4
    la   $a0, mensaje_impar
    syscall
fin_rec:

    # version iterativa
    # imprime el mensaje que indica que es iterativo
    li   $v0, 4
    la   $a0, mensaje_iterativo
    syscall

    move $a0, $s0
    jal  paridad_iterativa       # la funcion retorna 1 si es par, 0 si es impar
    move $s2, $v0

    # imprime el mensaje para el resultado
    li   $v0, 4
    la   $a0, mensaje_resultado
    syscall

    # comparacion para ver que mensaje imprimir
    beq  $s2, $zero, impr_impar_iter
    li   $v0, 4
    la   $a0, mensaje_par
    syscall
    j    fin_iter
impr_impar_iter:
    li   $v0, 4
    la   $a0, mensaje_impar
    syscall
fin_iter:

    li   $v0, 10
    syscall

# cuerpo de la version recursiva
paridad_recursiva:
    addi $sp, $sp, -4
    sw   $ra, 0($sp)

    # caso base n = 0, es par
    beq  $a0, $zero, caso_par

    # caso base n = 1, es impar
    li   $t0, 1
    beq  $a0, $t0, caso_impar

    # llamada recursiva a paridad con n - 2, paridad(n-2)
    addi $a0, $a0, -2
    jal  paridad_recursiva

    # restaura el valor de retorno, restablece la pila y retorna
    lw   $ra, 0($sp)
    addi $sp, $sp, 4
    jr   $ra

caso_par:
    li   $v0, 1
    j    fin_recursiva

caso_impar:
    li   $v0, 0

fin_recursiva:
    # restaura el valor de retorno, restablece la pila y retorna fuera de paridad
    lw   $ra, 0($sp)
    addi $sp, $sp, 4
    jr   $ra

# cuerpo de la version iterativa
paridad_iterativa:
loop_iter:
    slti $t0, $a0, 2           # $t0 = 1 si n < 2
    bne  $t0, $zero, salir_iter
    addi $a0, $a0, -2
    j    loop_iter

salir_iter:
    beq  $a0, $zero, par_iter
    li   $v0, 0
    j    fin_iterativa
par_iter:
    li   $v0, 1
fin_iterativa:
    jr   $ra
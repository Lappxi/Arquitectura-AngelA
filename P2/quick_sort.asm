.data
arreglo:    .word 34, 7, 23, 32, 5, 62, 31, 1, 11, 19
tamanno:    .word 10
mensaje_ordenado: .asciiz "Arreglo ordenado: "
espacio:    .asciiz " "

.text
.globl main

main:
    # llamamos a quicksort para todo el arreglo
    la   $a0, arreglo
    li   $a1, 0                 # low = 0
    lw   $a2, tamanno
    addi $a2, $a2, -1           # high = size-1
    jal  quicksort

    # imprimir el arreglo ya ordenado
    li   $v0, 4
    la   $a0, mensaje_ordenado
    syscall

    li   $t0, 0                 # i = 0
    lw   $t1, tamanno
bucle_imprimir:
    slt  $t2, $t0, $t1
    beq  $t2, $zero, fin_imprimir
    sll  $t3, $t0, 2            # offset = i*4
    la   $t4, arreglo
    add  $t4, $t4, $t3
    lw   $a0, 0($t4)            # cargar arreglo[i]
    li   $v0, 1
    syscall
    li   $v0, 4
    la   $a0, espacio
    syscall
    addi $t0, $t0, 1
    j    bucle_imprimir
fin_imprimir:
    li   $v0, 10
    syscall


# Cuerpo principal de la funcion quick sort
quicksort:
    # guardar contexto
    addi $sp, $sp, -20
    sw   $ra, 16($sp)
    sw   $a0, 12($sp)
    sw   $a1, 8($sp)
    sw   $a2, 4($sp)
    sw   $s0, 0($sp)            # usaremos $s0 para guardar el pivote

    # si low >= high, no hay nada que hacer
    slt  $t0, $a1, $a2
    beq  $t0, $zero, fin_qs

    # particionar y obtener el indice del pivote
    jal  partition
    move $s0, $v0               # $s0 = indice del pivote

    # llamada recursiva para la parte izquierda: low & pivote-1
    lw   $a0, 12($sp)
    lw   $a1, 8($sp)
    addi $a2, $s0, -1
    jal  quicksort

    # llamada recursiva para la parte derecha: pivote+1 & high
    lw   $a0, 12($sp)
    addi $a1, $s0, 1
    lw   $a2, 4($sp)
    jal  quicksort

fin_qs:
    # restaurar todo y volver
    lw   $s0, 0($sp)
    lw   $a2, 4($sp)
    lw   $a1, 8($sp)
    lw   $a0, 12($sp)
    lw   $ra, 16($sp)
    addi $sp, $sp, 20
    jr   $ra

# Cuerpo de la funcion partition, donde ocurre la magia del quick sort
partition:
    # el pivote es arr[high]
    sll  $t0, $a2, 2
    add  $t0, $a0, $t0
    lw   $t1, 0($t0)           # $t1 = pivote

    # i = low - 1
    addi $t2, $a1, -1

    # j = low
    move $t3, $a1

bucle_particion:
    slt  $t4, $t3, $a2         # j < high ?
    beq  $t4, $zero, fin_particion

    # cargar arr[j] para comparar
    sll  $t5, $t3, 2
    add  $t5, $a0, $t5
    lw   $t6, 0($t5)           # $t6 = arr[j]

    # si arr[j] <= pivote, intercambiar
    slt  $t7, $t1, $t6         # pivote < arr[j] ? (si es verdad, no intercambiamos)
    bne  $t7, $zero, no_intercambiar

    # incrementar i
    addi $t2, $t2, 1
    # intercambiar arr[i] y arr[j]
    sll  $t8, $t2, 2
    add  $t8, $a0, $t8
    lw   $t9, 0($t8)           # arr[i]
    sw   $t6, 0($t8)           # arr[i] = arr[j]
    sw   $t9, 0($t5)           # arr[j] = arr[i] (viejo)

no_intercambiar:
    addi $t3, $t3, 1
    j    bucle_particion

fin_particion:
    addi $t2, $t2, 1
    sll  $t8, $t2, 2
    add  $t8, $a0, $t8
    lw   $t9, 0($t8)           # arr[i+1]
    sll  $t5, $a2, 2
    add  $t5, $a0, $t5
    lw   $t6, 0($t5)           # arr[high] (pivote)
    sw   $t6, 0($t8)           # arr[i+1] = pivote
    sw   $t9, 0($t5)           # arr[high] = antiguo arr[i+1]

    move $v0, $t2              # devolver indice del pivote
    jr   $ra

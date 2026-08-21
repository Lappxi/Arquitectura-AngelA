.data
arreglo:    .word 38, 27, 43, 3, 9, 82, 10, 15, 21, 7
tamanno:    .word 10
auxiliar:   .space 40           # espacio para 10 enteros (10*4)
mensaje_ordenado: .asciiz "Arreglo ordenado: "
espacio:    .asciiz " "

.text
.globl main

main:
    # llamar a mergesort sobre todo el arreglo
    la   $a0, arreglo
    li   $a1, 0
    lw   $a2, tamanno
    addi $a2, $a2, -1
    jal  mergesort

    # imprimir arreglo ordenado
    li   $v0, 4
    la   $a0, mensaje_ordenado
    syscall

    li   $t0, 0
    lw   $t1, tamanno
bucle_imprimir:
    slt  $t2, $t0, $t1
    beq  $t2, $zero, fin_imprimir
    sll  $t3, $t0, 2
    la   $t4, arreglo
    add  $t4, $t4, $t3
    lw   $a0, 0($t4)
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

# Cuerpo principal de la funcion mergesort
mergesort:
    # guardar contexto en la pila
    addi $sp, $sp, -20
    sw   $ra, 16($sp)
    sw   $a0, 12($sp)
    sw   $a1, 8($sp)
    sw   $a2, 4($sp)
    sw   $s0, 0($sp)           # $s0 lo usaremos para guardar 'mid'

    # si low >= high, no hay nada que hacer
    slt  $t0, $a1, $a2
    beq  $t0, $zero, fin_ms

    # mid = (low + high) / 2
    add  $t0, $a1, $a2
    sra  $s0, $t0, 1

    # ordenar la mitad izquierda: mergesort(arr, low, mid)
    move $a2, $s0
    jal  mergesort

    # ordenar la mitad derecha: mergesort(arr, mid+1, high)
    lw   $a0, 12($sp)
    lw   $a1, 8($sp)
    lw   $a2, 4($sp)
    addi $a1, $s0, 1
    jal  mergesort

    # fusionar las dos mitades
    lw   $a0, 12($sp)
    lw   $a1, 8($sp)
    move $a2, $s0
    lw   $a3, 4($sp)
    jal  merge

fin_ms:
    lw   $s0, 0($sp)
    lw   $a2, 4($sp)
    lw   $a1, 8($sp)
    lw   $a0, 12($sp)
    lw   $ra, 16($sp)
    addi $sp, $sp, 20
    jr   $ra


# Cuerpo de la funcion merge, la que hace la magia para que todo se ordene
merge:
    # guardar registros que vamos a usar
    addi $sp, $sp, -16
    sw   $ra, 12($sp)
    sw   $s1, 8($sp)
    sw   $s2, 4($sp)
    sw   $s3, 0($sp)

    la   $t0, auxiliar          # $t0 = puntero al auxiliar
    move $t1, $a1               # i = low
    addi $t2, $a2, 1            # j = mid + 1
    move $t3, $a1               # k = low (indice en auxiliar)

bucle_merge:
    # salir del bucle si i > mid o j > high
    slt  $t4, $a2, $t1          # i > mid ?
    bne  $t4, $zero, copiar_resto
    slt  $t4, $a3, $t2          # j > high ?
    bne  $t4, $zero, copiar_resto

    # cargar arr[i] y arr[j]
    sll  $t5, $t1, 2
    add  $t5, $a0, $t5
    lw   $t6, 0($t5)            # $t6 = arr[i]
    sll  $t7, $t2, 2
    add  $t7, $a0, $t7
    lw   $t8, 0($t7)            # $t8 = arr[j]

    # comparar y poner el menor en el auxiliar
    slt  $t9, $t8, $t6          # arr[j] < arr[i] ?
    beq  $t9, $zero, usar_i
    # usar arr[j]
    sw   $t8, 0($t0)
    addi $t2, $t2, 1
    j    actualizar_k
usar_i:
    sw   $t6, 0($t0)
    addi $t1, $t1, 1
actualizar_k:
    addi $t0, $t0, 4
    addi $t3, $t3, 1
    j    bucle_merge

copiar_resto:
    # copiar los elementos que queden de la primera mitad (si los hay)
copiar_i:
    slt  $t4, $a2, $t1          # i > mid ?
    bne  $t4, $zero, copiar_j
    sll  $t5, $t1, 2
    add  $t5, $a0, $t5
    lw   $t6, 0($t5)
    sw   $t6, 0($t0)
    addi $t1, $t1, 1
    addi $t0, $t0, 4
    addi $t3, $t3, 1
    j    copiar_i

copiar_j:
    # copiar los elementos que queden de la segunda mitad
    slt  $t4, $a3, $t2          # j > high ?
    bne  $t4, $zero, copiar_fin
    sll  $t5, $t2, 2
    add  $t5, $a0, $t5
    lw   $t6, 0($t5)
    sw   $t6, 0($t0)
    addi $t2, $t2, 1
    addi $t0, $t0, 4
    addi $t3, $t3, 1
    j    copiar_j

copiar_fin:
    # copiar de auxiliar de vuelta al arreglo original en el rango [low, high]
    la   $t0, auxiliar
    sll  $t5, $a1, 2
    add  $t5, $a0, $t5          # puntero a arr[low]
    move $t4, $a1               # indice original

bucle_copia:
    slt  $t6, $a3, $t4          # t4 > high ? (terminamos)
    bne  $t6, $zero, fin_merge
    lw   $t7, 0($t0)
    sw   $t7, 0($t5)
    addi $t0, $t0, 4
    addi $t5, $t5, 4
    addi $t4, $t4, 1
    j    bucle_copia

fin_merge:
    lw   $s3, 0($sp)
    lw   $s2, 4($sp)
    lw   $s1, 8($sp)
    lw   $ra, 12($sp)
    addi $sp, $sp, 16
    jr   $ra

set -e
nasm -f bin boot.asm -o boot.bin
gcc -m32 -Os -Wall -ffreestanding -fno-pie -fno-stack-protector -fcf-protection=none -fno-asynchronous-unwind-tables -mgeneral-regs-only -c kernel.c -o kernel.o
ld -m elf_i386 -T link.ld --oformat binary kernel.o -o kernel.bin
if [ $(stat -c %s kernel.bin) -gt 16384 ]; then echo "Kernel too big"; exit 1; fi
truncate -s 16384 kernel.bin
cat boot.bin kernel.bin > arians.img
echo "Built Arians OS!"

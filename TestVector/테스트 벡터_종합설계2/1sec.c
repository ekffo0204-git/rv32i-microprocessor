#define HEX0 (*(volatile unsigned int *)0x1000)

void delay_1s() {
    for (volatile unsigned int i = 0; i < 5000000; i++) {
        __asm__ volatile("nop");
    }
}

int main(void) {
    int count = 0;

    while (1) {
        delay_1s();
        HEX0 = count % 10;
        count++;
    }
}

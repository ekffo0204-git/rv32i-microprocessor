#define HEX0 (*(volatile unsigned int *)0x1000)
#define HEX1 (*(volatile unsigned int *)0x1010)
#define HEX2 (*(volatile unsigned int *)0x1020)
#define HEX3 (*(volatile unsigned int *)0x1030)
#define HEX4 (*(volatile unsigned int *)0x1040)
#define HEX5 (*(volatile unsigned int *)0x1050)

int minutes = 0;
int seconds = 0;
int mseconds = 0;

void delay_1s() {
    for (volatile unsigned int i = 0; i < 50000; i++) {
        __asm__ volatile("nop");
    }
}

void tick() {
    mseconds++;
    if (mseconds >= 99) {
        mseconds = 0;
		seconds++;
    }
    if (seconds >= 60) {
        seconds = 0;
		minutes++;
    }
    if (minutes >= 60) {
        minutes = 0;
    }
}

void display_time() {
    HEX5 = minutes / 10;
    HEX4 = minutes % 10;
    HEX3 = seconds / 10;
    HEX2 = seconds % 10;
    HEX1 = mseconds / 10;
    HEX0 = mseconds % 10;
}

int main(void) {
    while (1) {
        delay_1s();
        tick();
        display_time();
    }
}


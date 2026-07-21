#define LED (*(volatile unsigned int *)0x2000)
#define HEX0 (*(volatile unsigned int *)0x1000)
#define HEX1 (*(volatile unsigned int *)0x1010)
#define HEX2 (*(volatile unsigned int *)0x1020)
#define HEX3 (*(volatile unsigned int *)0x1030)
#define HEX4 (*(volatile unsigned int *)0x1040)
#define HEX5 (*(volatile unsigned int *)0x1050)

void delay_ms(int ms) {
    for (volatile int i = 0; i < ms * 5000; i++) {
        __asm__ volatile("nop");
    }
}

void dot() {
    LED = 0xFF;
    delay_ms(100);
    LED = 0x00;
    delay_ms(100);
}

void dash() {
    LED = 0xFF;
    delay_ms(400);
    LED = 0x00;
    delay_ms(100);
}
/*
void send_A() { dot(); dash(); delay_ms(400); }
void send_B() { dash(); dot(); dot(); dot(); delay_ms(400); }
*/void send_C() { dash(); dot(); dash(); dot(); delay_ms(400); }
/*void send_D() { dash(); dot(); dot(); delay_ms(400); }
void send_E() { dot(); delay_ms(400); }
void send_F() { dot(); dot(); dash(); dot(); delay_ms(400); }
void send_G() { dash(); dash(); dot(); delay_ms(400); }
void send_H() { dot(); dot(); dot(); dot(); delay_ms(400); }
*/void send_I() { dot(); dot(); delay_ms(400); }
/*void send_J() { dot(); dash(); dash(); dash(); delay_ms(400); }
void send_K() { dash(); dot(); dash(); delay_ms(400); }
void send_L() { dot(); dash(); dot(); dot(); delay_ms(400); }
void send_M() { dash(); dash(); delay_ms(400); }
void send_N() { dash(); dot(); delay_ms(400); }
void send_O() { dash(); dash(); dash(); delay_ms(400); }
void send_P() { dot(); dash(); dash(); dot(); delay_ms(400); }
void send_Q() { dash(); dash(); dot(); dash(); delay_ms(400); }
*/void send_R() { dot(); dash(); dot(); delay_ms(400); }
void send_S() { dot(); dot(); dot(); delay_ms(400); }
/*void send_T() { dash(); delay_ms(400); }
void send_U() { dot(); dot(); dash(); delay_ms(400); }
*/void send_V() { dot(); dot(); dot(); dash(); delay_ms(400); }
/*void send_W() { dot(); dash(); dash(); delay_ms(400); }
void send_X() { dash(); dot(); dot(); dash(); delay_ms(400); }
void send_Y() { dash(); dot(); dash(); dash(); delay_ms(400); }
void send_Z() { dash(); dash(); dot(); dot(); delay_ms(400); }

void send_0() { dash(); dash(); dash(); dash(); dash(); delay_ms(400); }
void send_1() { dot(); dash(); dash(); dash(); dash(); delay_ms(400); }
void send_2() { dot(); dot(); dash(); dash(); dash(); delay_ms(400); }
void send_3() { dot(); dot(); dot(); dash(); dash(); delay_ms(400); }
void send_4() { dot(); dot(); dot(); dot(); dash(); delay_ms(400); }
void send_5() { dot(); dot(); dot(); dot(); dot(); delay_ms(400); }
void send_6() { dash(); dot(); dot(); dot(); dot(); delay_ms(400); }
void send_7() { dash(); dash(); dot(); dot(); dot(); delay_ms(400); }
void send_8() { dash(); dash(); dash(); dot(); dot(); delay_ms(400); }
void send_9() { dash(); dash(); dash(); dash(); dot(); delay_ms(400); }
*/

int main(){
	while (1) {
		HEX5 = 0x52;
	    send_R();

		HEX4 = 0x49;
		send_I();

		HEX3 = 0x53;
		send_S();

		HEX2 = 0xC;
		send_C();

		HEX1 = 0xFF;
		HEX0 = 0x56;
		send_V();
		
		HEX0=0xFE; HEX1=0xFE; HEX2=0xFE; HEX3=0xFE; HEX4=0xFE; HEX5 =0xFE;
		delay_ms(300);
    }
}

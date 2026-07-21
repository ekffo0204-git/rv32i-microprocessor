#include <stdio.h>
#include <stdint.h>


int regs[32]; //register(4byte = 32bit)
long pc;
long filesize;
unsigned int inst;
unsigned int opcode;
unsigned int funct3;
unsigned int funct7;
int imm;
unsigned int rs1;
unsigned int rs2;
unsigned int rd;

//memory
#define INST_MEM_SIZE 32*1024
#define DATA_MEM_SIZE 32*2048
unsigned int inst_mem[INST_MEM_SIZE];
int8_t data_mem[DATA_MEM_SIZE];	//signed int 8 bit

//funcion prototype
int init(char* filename);
void masking(unsigned int inst);
void R_operation(unsigned int inst);
void I_operation(unsigned int inst);
void U_operation(unsigned int inst);
void S_operation(unsigned int inst);
void J_operation(unsigned int inst);
void B_operation(unsigned int inst);
unsigned int masking_funct3();
unsigned int masking_funct7();
unsigned int masking_rd();
unsigned int masking_rs1();
unsigned int masking_rs2();
void print_reg();
void print_pc();

int main(int ac, char* av[]) {
	if (ac < 3) //option check
{
	printf("./practice.c filename mode\n");
	printf("mode 0: debugging\n");
	printf("mode 1: print register once\n");
	return -1;
}
	init(av[1]); //instruction setting
	pc = 96;
	inst = inst_mem[pc/4]; //1st instruction == inst_mem[0]
	
	if(*av[2] == '0'){  //mode 0: printing register each loop
		regs[2] = DATA_MEM_SIZE - 4;
		while(inst != 0){
		printf("inst_mem[%d]\n", pc/4);
		masking(inst_mem[pc/4]);
		print_reg();
		print_pc();
		inst = inst_mem[pc/4];
		}
	} else if (*av[2] == '1'){ //mode 1: print register after loop
		regs[2] = DATA_MEM_SIZE - 4;
		while(inst != 0){
		masking(inst_mem[pc/4]);
		inst = inst_mem[pc/4];
		}
		print_reg();
		print_pc();
	} else printf("Invalid Option\n");

	
}

unsigned int masking_funct3(unsigned int inst){
funct3 = inst & 0b111<<12;
funct3 = funct3>>12;
return funct3;
}
unsigned int masking_rd(unsigned int inst){
rd = inst & 0b11111<<7;
rd = rd>>7;
return rd;
}
unsigned int masking_rs1(unsigned int inst){
rs1 = inst & 0b11111<<15;
rs1 = rs1>>15;
return rs1;
}
unsigned int masking_rs2(){
rs2 = inst & 0b11111<<20;
rs2 = rs2>>20;
return rs2;
}
unsigned int masking_funct7(unsigned int inst){
funct7 = inst & 0b1111111<<25;
funct7 = funct7>>25;
return funct7;
}
//sorting instruction formats
void masking(unsigned int inst){
	opcode = inst&0b01111111;
	
	switch(opcode)
	{
		case(0b0000011): //load
		case(0b0010011): //reg-imm operation
		//type = "I";
		//regs[1] = pc;
		I_operation(inst);
		if(regs[0] != 0) regs[0] = 0;
		pc += 4;
		break;
          
		case(0b1100111): //jalr
                //type = "I";
		//regs[1] = pc;
                I_operation(inst);
		if(regs[0] != 0) regs[0] = 0;
                break;

		case(0b0110011):
	     	//type = "R";
		//regs[1] = pc;
		R_operation(inst);
		if(regs[0] != 0) regs[0] = 0;
		pc += 4;
		break;

		case(0b0100011):  
             	//type = "S";
		//regs[1] = pc;
		S_operation(inst);
		if(regs[0] != 0) regs[0] = 0;
		pc += 4;
		break;

		case(0b1100011):
             	//type = "B";
		//regs[1] = pc;
		B_operation(inst);
		if(regs[0] != 0) regs[0] = 0;
		break;

		case(0b0010111): //auipc
		case(0b0110111): //lui
             	//type = "U";
		//regs[1] = pc;
		U_operation(inst);
		if(regs[0] != 0) regs[0] = 0;
		pc += 4;
		break;

		case(0b1101111):
            	//type ="J";
		//regs[1] = pc;
		J_operation(inst);	
		if(regs[0] != 0) regs[0] = 0;
		break;

		default:
		 printf("Error Code\n");
		 break;

	}
	  
}

void R_operation(unsigned int inst){
        masking_funct3(inst);
	masking_funct7(inst);
	masking_rd(inst);
	masking_rs1(inst);
	masking_rs2(inst);

	long long int temp;
	int shamt = regs[rs2]&0b11111;

	switch(funct3){
		case(0b0): 
			if(funct7==0b0) //add
			{printf("ADD\n");
			regs[rd] = regs[rs1] + regs[rs2];}
			else //sub
			{printf("SUB\n");
			regs[rd] = regs[rs1] - regs[rs2];}
                       	break;
		case(0b100): //xor
			printf("XOR\n");
			regs[rd] = regs[rs1] ^ regs[rs2];
			break;
		case(0b110): //or
			printf("OR\n");
			regs[rd] = regs[rs1] | regs[rs2];
                        break;
		case(0b111): //and
			printf("AND\n");
			regs[rd] = regs[rs1] & regs[rs2];
                        break;
		case(0b001): //sll
			printf("SLL\n");
			regs[rd] = regs[rs1] << regs[rs2];
                        break;
		case(0b101):
	
			if(funct7==0b0100000 && regs[rs1]<0){ //sra sext
				printf("SRA Sign Extension (rs1<0)\n");
				regs[rd] = regs[rs1] >> shamt;
				printf("rs1: %X(%d)\n",regs[rs1], regs[rs1]); 
				printf("rd: %X(%d)\n", regs[rd],regs[rd]);
			} else if (funct7==0b0 && regs[rs1]<0){ //srl zext
				printf("SRL Zero Extension(rs1<0)\n");
				temp = regs[rs1] >> shamt;//sext
				temp = temp^0xFFFFFFFF<<(32-shamt);//zext(masking)
				regs[rd] = temp;

                                printf("srl ZEXT rd: %X(%d)\n", regs[rd],regs[rd]);
			}
			else{ //srl(rs1>0) && sra (rs1>0)
			      printf("SRL or SRA (rs1>0)\n");
				regs[rd] = regs[rs1] >> shamt;
				printf("rd: %X(%d)\n", regs[rd], regs[rd]);
			
			}
			break;
		case(0b010): //slt
			printf("SLT\n");
			regs[rd] = regs[rs1] < regs[rs2];
                        break;
		case(0b011): //sltu
			printf("SLTU\n");
			unsigned int urs1, urs2;
			urs1 = (unsigned int) regs[rs1];
			urs2 = (unsigned int) regs[rs2];
			regs[rd] = urs1 < urs2;
                        break;
		default:
			printf("Error code\n");
			break;
	}
}

void I_operation(unsigned int inst){
	opcode = inst&0b01111111;
	imm = inst & 0b111111111111<<20;
	imm = imm>>20;
	masking_rd(inst);
	masking_funct3(inst);
	masking_rs1(inst);
	masking_funct7(inst);
	unsigned int shamt = (inst&0x1f00000)>>20;
	unsigned int offset = (unsigned int) regs[rs1]+imm; //register address: unsigned 

	if(opcode == 0b0010011){ //regs-imm instructions
	switch(funct3){
		case(0b000)://addi
			printf("ADDI\n");
			regs[rd] = regs[rs1] + imm;
			break;
		case(0b100): //xori
			printf("XORI\n");
                        regs[rd] = regs[rs1] ^ imm;
                        break;
		case(0b110): //ori
                        printf("ORI\n");
                     regs[rd] = regs[rs1] | imm;
                        break;
		case(0b111): //andi
                        printf("ANDI\n");
                        regs[rd] = regs[rs1] & imm;
                        break;
		case(0b001): //slli
                        printf("SLLI\n");
                        regs[rd] = regs[rs1] << shamt;
                        break;
		case(0b101):
			if(funct7 == 0b0){//SRLI (zext)
			printf("SRLI\n");
                        uint32_t temp = ((uint32_t)regs[rs1]) >> imm;
                        regs[rd] = (int32_t) temp;
                        break;
			} else{ //SRAI
			printf("SRAI\n");
                        regs[rd] = regs[rs1] >> imm;
                        break;
			}
		case(0b010): //SLTI
                        printf("SLTI\n");
                        regs[rd] = regs[rs1] < imm;
                        break;
		case(0b011): //SLTIU
                        printf("SLTIU\n");
			unsigned int urs1, uimm;
                        urs1 = (unsigned int) regs[rs1];
                        uimm = (unsigned int) imm;
                        regs[rd] = urs1 < uimm;
                        break;
		default:
			printf("Error Code\n");
			break;
	}} else if (opcode == 0b0000011){ //load instruction
	if(offset>DATA_MEM_SIZE) printf("Load: offset value out of bound(offset: %d)\n", offset);

	else{
	switch(funct3){
		case(0b000): //LB
			printf("Load Byte\n");
			regs[rd] = data_mem[offset];
			printf("Load Result(rd): %d(%X)\n", regs[rd], regs[rd]);
			break;
		case(0b001): //LH
			unsigned int udata = 0xFF & data_mem[offset];
			printf("Load Half Word\n");
			regs[rd] = data_mem[offset+1]<<8 | udata; //high | low
			break;
		case(0b010): //LW
			printf("Load Word\n");
			unsigned int udata0 = 0xFF & data_mem[offset];
			unsigned int udata1 = (0xFF & data_mem[offset+1])<<8;
			unsigned int udata2 = (0xFF & data_mem[offset+2])<<16;
			regs[rd] = data_mem[offset+3]<<24 | udata2 |udata1 |udata0;
			break;
		case(0b100): //lbu
			printf("Load Byte Unsigned\n");
			regs[rd] = 0xFF&data_mem[offset];
			break;
		case(0b101): //lhu
                        printf("Load HalfWord Unsigned\n");
			unsigned int udata3 = 0xFF & data_mem[offset];
                        regs[rd] = 0xFFFF&(data_mem[offset+1]<<8 | udata3);
                        break;
		default:
			printf("Error Code\n");
			break;
}
	}} else{ //JALR
		printf("Jump And Link Register\n");
		if(imm&0x800) imm |= 0xFFFFF000; //sext
		regs[rd] = pc + 4; //return address
	        pc = regs[rs1] + imm;
		printf("imm: %d\n", imm);
		printf("PC: %d\n", pc);

}
}

void S_operation(unsigned int inst){
	masking_funct3(inst);
	masking_rs1(inst);
	masking_rs2(inst);
	int imm1 = inst & 0b11111<<7;
	imm1 = imm1>>7;
	int imm2 = inst & 0b1111111<<25;
	imm2 = imm2>>20;
	imm = imm1|imm2;
	unsigned int offset = (unsigned int) regs[rs1]+imm;
	if(offset>DATA_MEM_SIZE) printf("Store: offset value out of bound(offset: %d)\n", offset);
	else{
	switch(funct3){
	case(0b000): //sb
		printf("Store Byte\n");
		data_mem[offset] = regs[rs2]&0xFF;
		//printf("Store Result(data memory): %d(%X)\n", data_mem[offset], data_mem[offset]);
		break;
	case(0b001): //sh (Little Endian)
		printf("Store Half Word\n");
		data_mem[offset] = regs[rs2]&0xFF; //low 8bit
		data_mem[offset+1] = (regs[rs2]&(0xFF<<8))>>8; //high 8bit
		break;
	case(0b010): //sw
		printf("Store Word\n");
		data_mem[offset] = regs[rs2]&0xFF; //low
		data_mem[offset+1] = (regs[rs2]&0xFF00)>>8;
		data_mem[offset+2] = (regs[rs2]&0xFF0000)>>16;
		data_mem[offset+3] = (regs[rs2]&0xFF000000)>>24; //high
		int32_t result = 
    ((uint8_t)data_mem[offset]) |
    ((uint8_t)data_mem[offset+1] << 8) |
    ((uint8_t)data_mem[offset+2] << 16) |
    ((uint8_t)data_mem[offset+3] << 24);

printf("Store Result(data memory): %d (0x%08X)\n", result, result);
		break;
	default:
		printf("Error Code\n");
		break;
}}
}

void B_operation(unsigned int inst){
	masking_funct3(inst);
	masking_rs1(inst);
	masking_rs2(inst);
	//int imm : 32bit(4byte)
	imm = (inst&0x80000000)>>19 | (inst&0x80)<<4 | (inst&0x7e000000)>>20 | (inst&0xf00)>>7; //LSB == 00
	if(imm&0x1000) imm |= 0xFFFFE000; //sext
	unsigned int urs1, urs2;
        urs1 = (unsigned int) regs[rs1];
        urs2 = (unsigned int) regs[rs2];

	switch(funct3){
	
	case(0b000): //beq
		printf("BEQ\n");
		if(regs[rs1] == regs[rs2]) pc = pc + imm;
		else pc += 4;
		break;
	case(0b001): //bne
		printf("BNE\n");
		if(regs[rs1] != regs[rs2]) pc = pc + imm;
		else pc += 4;
		break;
	case(0b100): //blt
		printf("BLT\n");
		if(regs[rs1] < regs[rs2]) pc = pc + imm;
		else pc += 4;
		break;
	case(0b110): //bltu
		printf("BLTU\n");
		if(urs1 < urs2) pc = pc + imm;	
		else pc += 4;
		break;
	case(0b101): //bge
		printf("BGE\n");
		if(regs[rs1] >= regs[rs2]) pc = pc + imm;
		else pc += 4;
		break;
	case(0b111): //bgeu
		printf("BGEU\n");
		if(urs1 >= urs2) pc = pc + imm;
		else pc += 4;
		break;
	default:
		printf("Error Code\n");
                break;
	

}
}

void U_operation(unsigned int inst){
       masking_rd(inst);
       imm = inst & 0xFFFFF000;
       printf("%x\n", imm);
	
	if (opcode == 0b0110111) //lui
       {
	 printf("LUI\n");
	 regs[rd] = imm;
       }

       else //auipc
       {
	 printf("AUIPC\n");
	 regs[rd] = pc + imm;
       }
}

void J_operation(unsigned int inst){ //jal
	masking_rd(inst);
	imm = (inst&0x80000000)>>11 | (inst&0xff000) | (inst&0x100000)>>9 | (inst&0x7fe00000)>>20; //LSB = 0
	if(imm&0x100000) imm |= 0xFFF00000; //sext
	printf("Jump And Link\n");

	regs[rd] = pc + 4; //return address
	pc = pc + imm;
}

//input file
int init(char* filename)
{
	int i = 0;
	long inst = 0;
	// 1. file open
	FILE* fp = fopen(filename, "rb");


	// 2. file size
	fseek(fp, 0, SEEK_END);
	filesize = ftell(fp);
	rewind(fp);

	if (fp == NULL)
	{
		fprintf(stderr, "Error opening file.\n");
		return -1;
	}


	// 4. file reading
	fread(inst_mem, 4, filesize, fp);
	
	// 5. instruction check
	/*printf("File content in hexadecimal:\n");
	for (int i = 0; i < filesize; i++) {
		printf("inst: %lx\n", inst);
		printf("inst mem%d : %d\n ",i, inst_mem[i]);
	}*/

	
	//register reset
	for (i = 0; i < 32; i++)
	{
		regs[i] = 0;
	}

	//pc reset
	pc = 0;
	return 0;
}

void print_pc()
{
	printf("PC = %d\n\n", pc);
}

void print_reg()
{
	printf("x0   = %X(%d)		x8   = %X(%d)		x16  = %X(%d)		x24  = %X(%d)\n", regs[0],regs[0], regs[8],regs[8], regs[16], regs[16], regs[24],regs[24]);
	printf("x1   = %X(%d)		x9   = %X(%d)		x17  = %X(%d)		x25  = %X(%d)\n", regs[1],regs[1], regs[9],regs[9], regs[17], regs[17], regs[25],regs[25]);
	printf("x2   = %X(%d)		x10  = %X(%d)		x18  = %X(%d)		x26  = %X(%d)\n", regs[2],regs[2], regs[10],regs[10],regs[18], regs[18], regs[26],regs[26]);
	printf("x3   = %X(%d)		x11  = %X(%d)		x19  = %X(%d)		x27  = %X(%d)\n", regs[3],regs[3], regs[11],regs[11], regs[19],regs[19], regs[27],regs[27]);
	printf("x4   = %X(%d)		x12  = %X(%d)		x20  = %X(%d)		x28  = %X(%d)\n", regs[4],regs[4], regs[12],regs[12], regs[20],regs[20], regs[28],regs[28]);
	printf("x5   = %X(%d)		x13  = %X(%d)		x21  = %X(%d)		x29  = %X(%d)\n", regs[5],regs[5], regs[13],regs[13], regs[21],regs[21], regs[29],regs[29]);
	printf("x6   = %X(%d)		x14  = %X(%d)		x22  = %X(%d)		x30  = %X(%d)\n", regs[6],regs[5], regs[14],regs[14], regs[22],regs[22], regs[30], regs[30]);
	printf("x7   = %X(%d)		x15  = %X(%d)		x23  = %X(%d)		x31  = %X(%d)\n", regs[7],regs[7], regs[15],regs[15], regs[23],regs[23], regs[31], regs[31]);
	printf("\n");
}

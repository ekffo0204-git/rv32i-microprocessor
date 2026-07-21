//#include <stdio.h>
int fact(int n)
{
    if (n == 1)
        return 1;
    else
        return n * fact(n - 1);
}

int main() 
{ 
	//n: factorial number
    int n = 10;
	//int result = fact(n);
	//printf("%X\n", result);
    return fact(n);
}

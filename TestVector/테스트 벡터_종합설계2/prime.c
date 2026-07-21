//#include <stdio.h>

int main(void)
{
    int cnt, i;
    int num = 10000;

    for (i = num; i >= 2; i--)
    {
        cnt = 0;
        for (int j = 1; j <= i; j++)
        {
            if (i % j == 0)
                cnt++;
        }
        if (cnt == 2) // prime
            break;
    }

    if (i < 2)
        i = 0;
	//printf("%d\n", i);
    return i;
}


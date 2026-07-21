int main(){
	int num1 = 2772;
	int num2 = 3276;
	int gcd, i;
	for(i=1; i<=num1 && i<=num2; i++){
		if(num1%i==0 && num2%i==0) gcd=i;
	}
	return gcd;
}



extends Node
## funkcje generyczne typu easeOut itd.

func easeOutElastic(x: float, p1=2, p2=-10, s1=10, s2=0.75):
	const c4 = (2 * PI) / 3;
	return 0 if x == 0 else (1 if x == 1 else (pow(p1, p2 * x) * sin((x * s1 - s2) * c4) + 1))

func easeOutQuad(x: float):
	return 1 - (1 - x) * (1 - x)

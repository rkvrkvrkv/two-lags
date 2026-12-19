"""Independent count by generating functions, plus direct arithmetic and literature tests."""
from functools import lru_cache
from math import gcd, isqrt
import sys
if not __debug__:
    raise RuntimeError("Enable assertions.")

def ac(x):
    return [sum(a*b for a,b in zip(x,x[d:])) for d in range(len(x))]

# Compare with Tables 1-2, the seed, (26), and (24) cited in Section 1.
word = [0,1,-1,-1,1]
rotated = [-v for v in word[2:]+word[:2]]
assert rotated == [1,1,-1,0,-1] and ac(rotated) == [4,0,0,-1,-1]
assert ac([1,1,-2,-1,1]) == [8,0,-5,0,1]
h9 = [1,3,4,2,-2,-2,4,-3,1]
assert sum(h9)==8 and ac(h9)==[64,0,0,0,0,0,-1,0,1]
h9plus = [1,2,2,4,-1,-4,2,-2,1]
assert sum(h9plus)==5 and ac(h9plus)==[51,0,0,0,-14,0,0,0,1]
assert ac([1,1,-2])==[6,-1,-2]
print('Five literature or boundary examples checked.')

rows=[]
for b in range(2,14):
    for a in range(1,b):
        c=isqrt(3*a*a+b*b)
        if gcd(a,b)==1 and c*c==3*a*a+b*b:
            rows.append((a,b,c))
assert rows==[(4,11,13),(5,11,14),(3,13,14),(8,13,19)]
for (a,b,c),(p,t,disc,deriv) in zip(rows,[(5,1,2,3),(13,7,6,9),(13,10,5,6),(5,1,2,3)]):
    # Integer polynomial coefficients in ascending order, then evaluate.
    T=[[2],[0,1]]
    for n in range(2,b+1):
        next_poly=[0]+T[-1]
        for j,v in enumerate(T[-2]):
            next_poly[j]-=v
        T.append(next_poly)
    R=[-v for v in T[b]]
    R[0]+=8
    for j,v in enumerate(T[a]):
        R[j]-=3*v
    assert sum(v*t**j for j,v in enumerate(R))%p==0
    assert sum(j*v*t**(j-1) for j,v in enumerate(R) if j)%p==deriv!=0
    assert (t*t-4)%p==disc and disc not in {j*j%p for j in range(p)}
print('Energy-eight table and polynomial derivatives checked.')

# Number of vectors of length n allowing zeros at both ends.
# Group the signs of coordinates by tracking an ordinary coefficient of
# (sum_z u^(z*z) v^z)^n. For zero sum remove both zero-end events by
# inclusion-exclusion and halve by the global sign symmetry.
@lru_cache(None)
def coefficient(n,e,s):
    if n==0:
        return int(s==0 and e==0)
    if s*s>n*e or (s-e)%2:
        return 0
    if n==1:
        return int(e==s*s)
    return sum(coefficient(n-1,e-z*z,abs(s-z)) for z in range(-isqrt(e),isqrt(e)+1))

lines=open(sys.argv[1]).read().splitlines()
limits=[(2,18),(4,18),(8,18),(16,18),(32,12),(64,10),(128,9),(256,8)]
assert len(lines)==len(limits)+1
tot=hits=0
for row,(e,nmax) in zip(lines,limits):
    energy,n,observed,passed=map(int,row.split())
    assert (energy,n)==(e,nmax)
    expected=0
    for k in range(2,n+1):
        cnt=coefficient(k,e,0)-2*coefficient(k-1,e,0)+coefficient(k-2,e,0)
        assert cnt%2==0
        expected+=cnt//2
    assert expected==observed, (energy,expected,observed)
    # Energy 2*4^j admits a pair at every width, plus both orientations
    # of the third pattern for j>0. Energy 4^j admits only the second.
    assert passed == 2*((n-1)//4)*int(e>=4)+(n-1)*(e.bit_length()%2==0)
    tot+=expected
    hits+=passed
assert lines[-1]==f'Total {tot} {hits}'
print('Independent counts agree:',tot,'vectors and',hits,'matches.')

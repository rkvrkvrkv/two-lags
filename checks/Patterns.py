"""Enumerate displacement supports passing the tests in Sections 7–8.
A survivor is only a candidate, not an actual Hadamard matrix.
"""
def candidates(n, bishop):
    assert n >= 8 and n & (n-1) == 0
    for p in range(1, n//4):
        for q in range(1, p+1):
            if n % p and n % q:
                continue
            for crossed in (0, 1):
                if crossed and p%2 and q%2:
                    continue
                profile = [(3*p, (3+crossed)*q), (4*p, (4-crossed)*q)]
                if any(2*(n-a)*(n-b) < n*n//4 for a,b in profile):
                    continue
                if bishop and any(a == b for a,b in profile):
                    continue
                yield p, q, 'crossed' if crossed else 'straight', profile
for size, expect in [(8,(1,0)),(16,(8,6)),(32,(27,23)),(64,(83,77))]:
    for bishop in (False, True):
        matches = list(candidates(size,bishop))
        assert len(matches) == expect[int(bishop)]
        print('order',size,'bishop',bishop,'candidates',len(matches))
        if size == 32 and bishop:
            for row in matches:
                print(*row)

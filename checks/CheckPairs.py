"""Small algebra checks for the ordered-pair lemma, independent of existence."""
from collections import Counter
from itertools import product


def actual(row, d):
    return Counter(zip(row, row[d:] + row[:d]))


def check(row, d):
    k = len(row) + 1
    U, V = [1] + row + [-1, 0], [0] + row
    truth = actual(U, d)
    truth.subtract(actual(V, d))
    N = [1] + row
    M = [-1] + row[::-1]
    formula = Counter([(M[d], -1), (1, N[d])])
    formula.subtract([(M[d], 0), (0, N[d])])
    formula.update([(M[d-1], 0), (0, N[d-1])])
    formula.update((M[j], N[d-2-j]) for j in range(d - 1))
    formula.subtract((M[j], N[d-j]) for j in range(1, d))
    assert +formula == +truth and -formula == -truth, (k, row, d)
    return truth


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O")
    for k in (3, 5, 7):
        total = 0
        for seq in product((0, -1, 1), repeat=k - 1):
            values = [None] + [check(list(seq), j) for j in range(1, k)]
            for s in range(1, (k - 1)//2 + 1):
                if values[s] != values[2*s]:
                    break
                assert all(seq[i] == 1 and seq[-1-i] == -1 for i in range(2*s))
            else:
                raise AssertionError(seq)
            total += 1
        print("k", k, "words", total, "all identities checked")

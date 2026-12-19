"""Finite consistency tests for the ordered pairs in section 4 and Lemma 4.

Run with Python 3.10+ and assertions enabled. These are not proofs.
"""
from collections import Counter


def invariant_sets(n):
    """All non-singleton supports containing 0 fixed by 2x+u for some u mod n.

    The shift x -> x+u conjugates 2x+u to doubling. Enumerate all unions
    of doubling cycles, then rotate each set so that it contains 0.
    """
    remaining = set(range(n))
    unions = [0]
    while remaining:
        i = min(remaining)
        cycle = 0
        while i in remaining:
            remaining.remove(i)
            cycle |= 1 << i
            i = (2 * i) % n
        unions += [s | cycle for s in unions]
    mask = (1 << n) - 1
    result = set()
    for support in unions:
        if support.bit_count() < 2:
            continue
        t = support
        while t:
            offset = (t & -t).bit_length() - 1
            result.add(((support | (support << n)) >> offset) & mask)
            t &= t - 1
    return result


def two_cycles(limit=79):
    # Every counterexample can be translated by -min(S) as ordinary integers.
    # This preserves membership in [0,k) and the two affine symmetries.
    sets = {n: invariant_sets(n) for n in range(1, limit + 1, 2)}
    pairs = candidates = 0
    for h in sets:
        for k in range(h - 4, 0, -4):
            pairs += 1
            candidates += len(sets[k])
            assert sets[h].isdisjoint(sets[k]), (h, k)
    print(f'Lemma 4 up to h={limit}: {pairs} pairs, {candidates} candidates, no exceptions.')
    # The congruence h == k (mod 4) matters.
    s = {0, 1, 2, 4}
    assert {(2 * i + 2) % 5 for i in s} == {(2 * i) % 7 for i in s} == s


def pair_counts(word, d):
    return Counter((v, word[(i + d) % len(word)]) for i, v in enumerate(word))


def ordered_pairs(limit=79):
    # Use distinct formal symbols. Identifying symbols preserves an identity.
    checks = 0
    for k in range(3, limit + 1, 2):
        core = list(range(1, k))
        plus, minus = '+', '-'
        u = [plus] + core + [minus, 0]
        v = [0] + core
        m, n = [minus] + core[::-1], [plus] + core
        for d in range(1, k):
            actual = pair_counts(u, d)
            actual.subtract(pair_counts(v, d))
            expected = Counter([(m[d], minus), (plus, n[d]),
                                (m[d - 1], 0), (0, n[d - 1])])
            expected.subtract([(m[d], 0), (0, n[d])])
            expected.update((m[j], n[d - 2 - j]) for j in range(d - 1))
            expected.subtract((m[j], n[d - j]) for j in range(1, d))
            assert actual == expected, (k, d)
            checks += 1
    print(f'Ordered pairs up to k={limit}: {checks} identities checked.')


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('Assertions must be enabled.')
    ordered_pairs()
    two_cycles()

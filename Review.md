# What was checked

This record accompanies [v1 of the paper](Two-Lags.pdf). All review passes in this project were AI-assisted. They do not constitute independent human peer review.

## Earlier results

The search covered aperiodic autocorrelation, high-energy ternary sequences, canonical and noncanonical Huffman sequences, prescribed autocorrelation, reciprocal polynomial factors under substitution, group-ring multipliers and the motivating board questions. Searches included English and Russian terms and arXiv full-text results. No earlier proof of the entire classification was located in the sources checked as of 19 December 2026. This is a limited search, with no assertion of historical priority.

| Source | Overlap and distinction |
|---|---|
| [Hollon, Rangaswamy and Setlur (2019), Tables 1–2](https://doi.org/10.1007/s10801-018-0835-1) | Their length-five ternary word yields the energy-four example after a particular rotation and sign change. Table 2 gives the same aperiodic autocorrelations. General rotations do not preserve them. |
| [Svalbe, Paganin and Petersen, preprint p. 3 and Eq. (26)](https://arxiv.org/pdf/1910.13823) | The energy-eight example specializes their five-entry seed. The seed has a middle-lag value of −5 at these parameters, outside the small-sidelobe condition used there. Direct multiplication of the word in (26) gives sum 8, energy 64 and positive-lag values −1 at 6 and 1 at 8. This shows why zero sum matters. |
| [Petersen, Paganin and Svalbe, §VI, (23)–(24)](https://arxiv.org/pdf/2106.02269) | Earlier noncanonical families already have two positive lags. The displayed length-nine example has sum 5 and energy 51. |
| [Katz, Rahman and Ward, Theorem 1.1](https://arxiv.org/pdf/2308.07467) | Classification of factors giving the same prescribed autocorrelation. Here determining admissible autocorrelations is also part of the problem. |
| [Banerjee and Kundu, Theorems 2 and 4](https://doi.org/10.1016/j.jnt.2023.09.001) | The odd substitution step in Lemma 1 is their Theorem 2. Compare their first-doubling alternative in Theorem 4. |
| [Vahlen–Capelli criterion, as stated by Sarkar and Singh, Proposition 2.3](https://arxiv.org/pdf/1604.08303) | Gives a second justification for binomial irreducibility over the field used in Section 2. |
| [Gordon and Schmidt, Results 2.2 and 2.5](https://doi.org/10.1007/s10623-015-0153-8) | Classical group-ring multiplier arguments underlie the fixed-sign calculation. The proof here must match the shifts for the two signs. |

The historical motivation came from J. J. Sylvester’s [2511](https://www.woollymathematics.com/problem?problem_id=2511) and [2823](https://www.woollymathematics.com/problem?problem_id=2823) in the *Educational Times*. The two-lag classification is an extension devised in this project. The historical questions have recorded solutions.

## Direct enumeration

[Enumerate.cpp](checks/Enumerate.cpp) generates zero-sum integer vectors with the indicated squared norm. Leading and trailing zeros are suppressed and the first coefficient is positive. Reversals and different spacings remain separate when they produce distinct vectors. Each row covers every length from 2 through the stated maximum, both inclusive.

| Energy | Maximum length | Vectors tested | At most two nonzero positive lags |
|---:|---:|---:|---:|
| 2 | 18 | 17 | 17 |
| 4 | 18 | 2,040 | 8 |
| 8 | 18 | 728,297 | 25 |
| 16 | 18 | 180,403,932 | 8 |
| 32 | 12 | 13,233,176 | 15 |
| 64 | 10 | 8,409,582 | 4 |
| 128 | 9 | 10,472,192 | 12 |
| 256 | 8 | 6,822,081 | 2 |
| **Total** | | **220,071,317** | **91** |

All 91 surviving vectors matched the predicted sets exactly. The search uses the remaining squared norm and the Cauchy inequality to prune prefixes. Correlations are computed directly, stopping once three nonzero positive lags are seen. Predictions are constructed separately after each enumeration. The [saved output](checks/Enumerate.log) is checked on rerun.

[Crosscheck.py](checks/Crosscheck.py) counts all inputs by a second method. Let $A(n,E)$ count vectors with zero sum and energy $E$ without endpoint restrictions. The count used in the test is
$[A(n,E)-2A(n-1,E)+A(n-2,E)]/2$
by inclusion-exclusion and sign symmetry. The script computes coefficients by convolution. It also recomputes the literature examples and the finite table with explicit coefficient polynomials.

## Other checks and limits

- [Energy.lean](lean/Energy.lean) checks all coprime pairs $1\leq a<b\leq13$ for which $3a^2+b^2$ is a square, and the four modular witnesses. The theorem `EnergyEight.classifiedWithWitness` quantifies over all natural square roots and all natural common divisors. Its [axiom report](lean/Energy.log) is empty of dependencies. The bound $b\leq13$, the interpretation of the derivative recurrence and the reciprocal-factor argument are proved in the manuscript.
- [CheckPairs.py](checks/CheckPairs.py) verifies the ordered-pair identities and induction on all 819 three-symbol words for $k=3,5,7$. [Cycles.py](checks/Cycles.py) checks 1,560 identities with distinct formal symbols. It tests 1,235,691 normalized candidates over 380 pairs of odd moduli $1\leq k<h\leq79$ congruent modulo four. The same candidate can occur at multiple pairs. The example $S=\{0,1,2,4\}$ at $(k,h)=(5,7)$ shows that the congruence assumption matters.
- [Patterns.py](checks/Patterns.py) enumerates candidate supports under the necessary conditions of Section 8 at orders 8, 16, 32 and 64. Its optional diagonal filter is called `bishop`. Finding a support does not construct a board.

These computations test consequences of the proof. They cannot establish a classification at arbitrary lengths and energies.

# Zero-sum integer sequences with power-of-two energy and at most two nonzero aperiodic autocorrelations

**Working preprint v1 · 19 December 2026**  
[Diderot OA:eb2854ff](https://projectdiderot.com/papers/eb2854ff-78d0-4259-919d-b04ee316c2f8) · math.CO · [CC BY 4.0 for the paper](https://creativecommons.org/licenses/by/4.0/)  
[Paper (PDF)](Two-Lags.pdf) · [LaTeX source](Two-Lags.tex) · [Verification notes and prior work](Review.md) · [Lean 4](lean/Energy.lean)

Kirill Romashov initiated this research project. ChatGPT developed the extension, arguments, manuscript, code and tests. The proof is open to independent review. The general theorem has not been peer reviewed or formally verified.

## What is being classified?

Take a finite integer word, extend it by zeros and multiply it term by term by a shifted copy. Let $C(t)=\sum_j x_j x_{j+t}$ be the sum of those products. Suppose the word sums to zero, its energy $C(0)$ is a power of two, and at most two positive shifts give a nonzero result.

Theorem 1 gives the following exhaustive list up to translation, reversal, global sign, multiplication by a nonnegative integral power of two and uniform spacing of successive sites by a positive integer. The table shows unit spacing and unit scale.

| Word | Energy | Nonzero pairs (positive shift, correlation) |
|---|---:|---|
| (1, −1) | 2 | (1, −1) |
| (1, 1, −1, 0, −1) | 4 | (3, −1), (4, −1) |
| (1, 1, −2, −1, 1) | 8 | (2, −5), (4, 1) |

In particular the two nonzero positive shifts can only be in the ratio **3 to 4** or **1 to 2**. The result concerns exhaustiveness under the stated assumptions. Both length-five patterns have precedents in the literature. See Section 1 of the paper for the precise overlaps.

The final sections treat signed displacement pairs in real vector spaces and a different convention on balanced Hadamard boards. For order 32 the stated necessary tests allow 27 candidate supports up to transposition, or 23 if all diagonal classes must vanish. Existence of such a board is left open.

## Reproduce the checks

Use Python 3.10 or later with the standard library, a C++17 compiler and, optionally, Lean 4.19.0 with the core library only. Run these commands from the repository root.

```sh
sh verify.sh             # numerical and combinatorial checks
sh verify.sh --lean      # repeat those checks and replay the §1 finite certificate
```

The C++ test compares every qualifying word with the predicted list over the finite ranges in [Review.md](Review.md). A separate Python recurrence verifies how many inputs were checked. Lean proves the finite table under the bound in Section 1. The proof of the bound, the descent, the multiplier argument and the general classification remain pencil-and-paper mathematics.

To typeset the paper, run `pdflatex -halt-on-error Two-Lags.tex` twice, or until references stabilize. The author-supplied PDF is included.

## Review welcome

[Open an issue](https://github.com/rkvrkvrkv/two-lags/issues/new) with a counterexample, a specific inference to check, or a reference to an earlier classification with the same hypotheses. Detailed checks of the descent in Section 2 and the synchronization of the two signs in Section 3 would be especially useful.

"""Independent two-step per-task SciPy LP for bounded concentration."""
import argparse
import numpy as np
from scipy.optimize import linprog

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--stress", action="store_true", help="run 600 variable-size cases")
stress = parser.parse_args().stress
rng = np.random.default_rng(221226 if stress else 8007)
cases = 600 if stress else 20
for i in range(cases):
    n, k = (int(rng.integers(5, 35)), int(rng.integers(1, 8))) if stress else (8, 5)
    M = rng.integers(0, 2, (k, n))
    M[:, 1] = M[:, 0]
    l = rng.random(n) * .4 / n if stress else rng.random(n) * .04
    u = l + rng.random(n) * .3 + (1.1 / n if stress else .11)
    t = rng.random(k)
    obj = np.r_[np.zeros(n), 1]
    eq = [np.r_[np.ones(n), 0]]
    bounds = [*zip(l, u), (0, None)]
    p = linprog(obj, A_ub=np.vstack((np.c_[M, -np.ones(k)], np.c_[-M, -np.ones(k)])),
                b_ub=np.r_[t, -t], A_eq=eq, b_eq=[1], bounds=bounds, method="highs")
    assert p.success
    # Minimize maximum original weight at optimum residual (tiny numerical slack).
    q = linprog(obj, A_ub=np.vstack((np.c_[M, np.zeros(k)], np.c_[-M, np.zeros(k)],
                                   np.c_[np.eye(n), -np.ones(n)])),
                b_ub=np.r_[t+p.fun+1e-10, -t+p.fun+1e-10, np.zeros(n)],
                A_eq=eq, b_eq=[1], bounds=bounds, method="highs")
    assert q.success
    f = lambda a: ','.join(format(float(v), '.17g') for v in np.ravel(a))
    print(f'a <- check_feasibility(matrix(c({f(M)}),{k},{n},byrow=TRUE),c({f(t)}),lower=c({f(l)}),upper=c({f(u)})); stopifnot(abs(a$upper-{p.fun:.17g})<1e-7,abs(a$min_max_weight-{q.fun:.17g})<1e-7)')
print(f'cat("PASS {cases} bounded concentration cases vs independent two-step SciPy LP\\n")')

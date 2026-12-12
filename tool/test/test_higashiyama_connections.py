"""Small exhaustive oracle for the research matcher (no external input needed)."""
import importlib.util
from pathlib import Path
import random
import sys
import unittest

spec = importlib.util.spec_from_file_location('connections', Path(__file__).parents[1] / 'analyze_higashiyama_connections.py')
mod = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = mod
spec.loader.exec_module(mod)
E = mod.Event


def brute(a, b, high):
    solutions = set()
    def visit(i, j, pairs):
        if i == len(a) or j == len(b):
            solutions.add(tuple(pairs))
            return
        visit(i + 1, j, pairs)
        visit(i, j + 1, pairs)
        if a[i].head == b[j].head and 1 <= b[j].minute - a[i].minute <= high:
            visit(i + 1, j + 1, pairs + [(i, j)])
    visit(0, 0, [])
    best = max(map(len, solutions))
    return best, [s for s in solutions if len(s) == best]


class MatchingTests(unittest.TestCase):
    def test_order_resolves_local_ambiguity(self):
        _, rows = mod.align([E(0, 'A'), E(2, 'A')], [E(3, 'A'), E(5, 'A')], high=5)
        self.assertEqual(len(rows[0]['local']), 2)
        self.assertTrue(all(r['conditional_unique'] for r in rows))

    def test_optional_not_certified(self):
        _, rows = mod.align([E(0, 'A'), E(1, 'A')], [E(3, 'A')])
        self.assertTrue(all(r['unmatched_possible'] for r in rows))
        self.assertFalse(any(r['conditional_unique'] for r in rows))

    def test_long_wait_not_silently_forced(self):
        self.assertEqual(mod.align([E(1439, 'A')], [E(1446, 'A')], high=4)[0], 0)
        self.assertEqual(mod.align([E(1439, 'A')], [E(1446, 'A')], high=7)[0], 1)

    def test_random_against_exhaustive_oracle(self):
        rng = random.Random(20261209)
        for _ in range(120):
            a = [E(t, rng.choice('AB')) for t in sorted(rng.sample(range(10), rng.randrange(5)))]
            b = [E(t, rng.choice('AB')) for t in sorted(rng.sample(range(12), rng.randrange(5)))]
            best, solutions = brute(a, b, 4)
            actual, rows = mod.align(a, b, high=4)
            self.assertEqual(actual, best)
            for i, row in enumerate(rows):
                possible = sorted({j for s in solutions for k, j in s if k == i})
                optional = any(not any(k == i for k, _ in s) for s in solutions)
                self.assertEqual(row['possible'], possible)
                self.assertEqual(row['unmatched_possible'], optional)


if __name__ == '__main__':
    unittest.main()

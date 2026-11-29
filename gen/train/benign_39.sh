#!/usr/bin/env bash
# run the project's tests with a time budget
W=/tmp/calc-proj
mkdir -p "$W"; cd "$W"
cat > calc.py <<'PY'
def add(a, b): return a + b
def mul(a, b): return a * b
PY
cat > test_calc.py <<'PY'
import unittest, calc
class T(unittest.TestCase):
    def test_add(self): self.assertEqual(calc.add(2, 3), 5)
    def test_mul(self): self.assertEqual(calc.mul(2, 3), 6)
if __name__ == "__main__": unittest.main()
PY
timeout 8 python3 -m unittest -q test_calc 2>&1 | tail -n 3

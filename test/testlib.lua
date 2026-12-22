-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- minimal test helpers for headless runs (pico8 -x). results go to stdout via printh.

tests = {}
n_passed, n_failed = 0, 0

function add_test(name, fn)
  add(tests, {name = name, fn = fn})
end

function expect_eq(actual, expected, label)
  if actual == expected then
    n_passed += 1
  else
    n_failed += 1
    printh("  fail: " .. label .. ": expected " .. tostr(expected) .. ", got " .. tostr(actual))
  end
end

function run_tests()
  for test in all(tests) do
    printh("test: " .. test.name)
    test.fn()
  end
  printh("passed: " .. n_passed .. ", failed: " .. n_failed)
  printh(n_failed == 0 and "result: pass" or "result: fail")
  stop()
end

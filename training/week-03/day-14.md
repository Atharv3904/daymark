Day 14 — Token-Lean Automated Testing
Day 14 started
Today we'll learn how to test Dart applications properly, especially the architecture we've been building for DayMark.

According to your curriculum, Day 14 focuses on:

1. Unit testing.
2. Testing Streams.
3. Testing asynchronous repositories.
4. Testing edge cases.
5. Table-Driven Test Generation.

Today's deliverable

A high-coverage unit test suite generated from interface contracts and specification tables.

AI technique: Give the AI agent only the target interface and SPEC.md edge cases. Ask it to generate compact, parameterized test loops instead of repetitive test blocks.
Lesson 1 — What is Unit Testing?
Imagine your DayMark application has a method:
int calculateTotal(List<int> prices) {
return prices.fold(0, (sum, price) => sum + price);
}

For example:
calculateTotal([100, 200, 300]);

Expected result:
600

But how do we know this method works correctly for every situation?

We write a test.

Unit testing means testing a small, individual unit of code to verify that it behaves as expected.

3. Which tool should you use?
   Testing type Tool
   Dart function unit testing flutter test
   Cubit/BLoC testing bloc_test + flutter_test
   Repository unit testing flutter_test + mocks
   Backend API testing Postman
   Flutter UI testing flutter_test
   End-to-end testing integration_test

4. Remember this simple difference
   Unit Testing
   Does this individual function work correctly?

API Testing
Does this endpoint communicate correctly with the backend?

Integration Testing
Do multiple components work correctly together? - we learned that unit testing verifies a small, individual unit of code.

AAA - Arrange Act Assert ,

Without testing
You write code → Run application → Manually check output → Find bugs.
With unit testing
You write code → Run automated tests → Get pass/fail results.

Lesson 2 — Understand a Dart Unit Test
Dart uses the test package for unit testing. Flutter projects commonly use flutter_test.

Install the Dart test package if you're working in a pure Dart project:

import 'package:test/test.dart';

int calculateTotal(List<int> prices) {
return prices.fold(0, (sum, price) => sum + price);
}

void main() {
test('calculates total price correctly', () {
final result = calculateTotal([100, 200, 300]);

    expect(result, 600);

});
}

Understand three important functions
Function Purpose
test() Defines one test case
expect() Checks the actual result against expected result
group() Organizes related tests

Run:
dart test

Lesson 3 — What are Edge Cases?
An edge case is an unusual or boundary situation that can cause unexpected behavior.
Lesson 3 — What are Edge Cases?
An edge case is an unusual or boundary situation that can cause unexpected behavior.

Suppose we have a method:
int getFirstTaskId(List<int> taskIds) {
return taskIds.first;
}

It works when the list contains values:
getFirstTaskId([1, 2, 3]); // 1

But what happens with an empty list?
getFirstTaskId([]); // Error

Lesson 4 — Table-Driven Testing -
Imagine you need to test a pagination function.

You want to verify:

- First page.
- Middle page.
- Last page.
- Empty data.
- Invalid page number.
  Approach A — Repetitive tests
  test('first page', () {
  expect(calculateOffset(1, 10), 0);
  });

test('second page', () {
expect(calculateOffset(2, 10), 10);
});

test('third page', () {
expect(calculateOffset(3, 10), 20);
});

This repeats almost the same test structure.
Approach B — Table-driven tests
Instead, prepare test cases in a table:
Page Page size Expected offset
1 10 0
2 10 10
3 10 20
5 20 80

Then use a loop:
import 'package:test/test.dart';

int calculateOffset(int page, int limit) {
return (page - 1) \* limit;
}

void main() {
final cases = [
(1, 10, 0),
(2, 10, 10),
(3, 10, 20),
(5, 20, 80),
];

for (final testCase in cases) {
test(
'page ${testCase.$1}, limit ${testCase.$2}',
() {
final result = calculateOffset(
testCase.$1,
testCase.$2,
);

        expect(result, testCase.$3);
      },
    );

}
}

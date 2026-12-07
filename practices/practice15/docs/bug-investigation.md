# A real UsersModel lifetime bug

Reproduced and fixed with Codex during Practice 15 preparation on 2026-12-07. This is a current debugging exercise, not a reconstructed personal memory or an observed physical-phone crash.

## Five beats

1. **Symptom.** Dispose UsersModel while a repository call is pending; when the call finishes, Flutter reports “A UsersModel was used after being disposed.”
2. **Hypothesis ruled out.** Error-specific handling might explain the failure. The first regression case completes with a connection error; the next completes successfully and still fails, so a network error is not required.
3. **What found it.** A delayed fake reproduces the problem without a real network. The stack points to notifyListeners in the load method's finally block; createUser has the same late-notification problem.
4. **Fix.** Track the model's own disposal, ignore results received after disposal, guard notifications and avoid starting new work on an already disposed model. No BuildContext or widget mounted property is introduced into the model.
5. **Habit.** When adding asynchronous model operations, test both success and failure after disposal, then check other methods with an await followed by notifyListeners.

## Reproduction and verification

Run from the Users root:

```sh
flutter test test/features/users/users_model_test.dart
```

Before the fix, all three new lifetime cases failed: late failed load, late successful load and late createUser. The original two model tests still passed.

The [regression tests](../test/features/users/users_model_test.dart) and [fix](../lib/features/users/users_model.dart) keep the incident reviewable.

## Limit

The guard prevents late local mutations and notifications. It does not cancel an HTTP request or undo a server-side create operation.

## Speaking version

“During Practice 15 preparation, we reproduced a lifetime bug in UsersModel using a delayed fake repository. We first tested the error path, but the successful path failed too, so the cause was independent of the network result. The stack pointed to notifyListeners after dispose, and the create method had the same problem. We added a model-owned disposal guard and regression tests for all three cases. My takeaway is to test what happens when asynchronous work outlives its owner, not just whether the request succeeds.”

This script describes the recorded investigation. Rephrase it after reading and running the test; do not claim that you personally discovered the bug unaided.

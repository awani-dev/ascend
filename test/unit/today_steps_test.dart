import 'package:ascend/features/zad/domain/today_steps.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:flutter_test/flutter_test.dart';

/// Each step with how much of it is done.
Map<ZadStep, double> _steps({
  Set<ZadStep> done = const {},
  int goal = 10,
  int read = 0,
  int answered = 0,
  int left = 0,
  bool withDhikr = false,
}) => {
  for (final step in todaySteps(
    done: done,
    goal: goal,
    read: read,
    answered: answered,
    left: left,
    withDhikr: withDhikr,
  ))
    step.step: step.isDone ? 1 : step.share,
};

void main() {
  test('only what is used is a step', () {
    expect(_steps(), {ZadStep.read: 0});
    expect(_steps(goal: 0), isEmpty);
    expect(_steps(left: 4, withDhikr: true).keys, ZadStep.values);
  });

  test('a step fills until it is done', () {
    expect(_steps(read: 4), {ZadStep.read: 0.4});
    expect(_steps(read: 12), {ZadStep.read: 1});
    expect(_steps(answered: 3, left: 1)[ZadStep.review], 0.75);
    expect(_steps(answered: 4)[ZadStep.review], 1);
  });

  test('what was done today stays done', () {
    // The goal was raised, and more verses were added.
    const done = {ZadStep.read, ZadStep.review, ZadStep.dhikr};
    final steps = _steps(
      done: done,
      goal: 50,
      read: 10,
      left: 5,
      withDhikr: true,
    );
    expect(steps, {for (final step in done) step: 1.0});
    expect(_steps(done: done, read: 10).keys, [ZadStep.read, ZadStep.review]);
  });
}

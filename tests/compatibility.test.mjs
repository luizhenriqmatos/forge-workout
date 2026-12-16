import test from 'node:test';
import assert from 'node:assert/strict';

import {
  lastExerciseLog,
  remainingSeconds,
  shouldStartRest
} from '../src/services/workoutRules.mjs';

test('CT13: exercício sem histórico', () => {
  const result = lastExerciseLog([], 'rosca-martelo');

  assert.equal(result, null);
});

test('CT14: cronômetro não fica negativo', () => {
  const result = remainingSeconds(1000, 5000);

  assert.equal(result, 0);
});

test('CT15: cardio não inicia descanso', () => {
  const exercise = {
    id: 'cardio',
    sets: 1,
    cardio: true
  };

  assert.equal(shouldStartRest(exercise, 1), false);
});

/** Regras puras, sem efeitos colaterais, para integrar gradualmente ao FORGE. */
export function lastExerciseLog(sessions, exerciseId) {
  if (!Array.isArray(sessions)) return null;
  return sessions.flatMap(s => Array.isArray(s.logs) ? s.logs : [])
    .filter(l => l.exerciseId === exerciseId && typeof l.completedAt === 'string')
    .sort((a,b) => b.completedAt.localeCompare(a.completedAt))[0] ?? null;
}
export function validateWeight(value) {
  if (typeof value !== 'string' && typeof value !== 'number') return false;
  const raw = String(value).trim();
  if (!raw || !/^\d+(?:[.,]\d+)?$/.test(raw)) return false;
  const n = Number(raw.replace(',', '.'));
  return Number.isFinite(n) && n >= 0 && n <= 9999;
}
export function nextWeight(weights, exerciseId, input) {
  if (!validateWeight(input)) throw new RangeError('Carga inválida');
  return { ...weights, [exerciseId]: Number(String(input).replace(',', '.')) };
}
export function appendSet(active, exercise, input, now, id) {
  if (!active) throw new Error('Nenhuma sessão ativa');
  const planned = exercise.sets || 2;
  const existing = active.logs.filter(l => l.exerciseId === exercise.id);
  if (existing.length >= planned) throw new Error('Todas as séries já foram concluídas');
  if (existing.some(l => l.setNumber === existing.length + 1)) throw new Error('Série duplicada');
  const isCardio = Boolean(exercise.cardio);
  if (!isCardio && !validateWeight(input.weightKg)) throw new RangeError('Carga obrigatória ou inválida');
  if (!isCardio && (!Number.isInteger(input.reps) || input.reps < 1 || input.reps > 999)) throw new RangeError('Repetições inválidas');
  if (isCardio && (!Number.isInteger(input.durationSeconds) || input.durationSeconds < 1)) throw new RangeError('Duração inválida');
  if (active.logs.some(l => l.id === id)) throw new Error('Identificador duplicado');
  const log = {id,exerciseId:exercise.id,setNumber:existing.length+1,reps:isCardio?null:input.reps,weightKg:isCardio?null:Number(String(input.weightKg).replace(',','.')),durationSeconds:isCardio?input.durationSeconds:null,completedAt:now};
  return {...active,logs:[...active.logs,log]};
}
export function remainingSeconds(end, now) {
  if (!Number.isFinite(end) || !Number.isFinite(now)) return 0;
  return Math.max(0, Math.ceil((end - now) / 1000));
}
export function shouldStartRest(exercise, completedCount) {
  return !exercise.cardio && completedCount < (exercise.sets || 2);
}

import type { Exercise, Session, SetLog } from '../model';
export function lastExerciseLog(sessions: Session[], exerciseId: string): SetLog | null;
export function validateWeight(value: string | number): boolean;
export function nextWeight(weights: Record<string, number>, exerciseId: string, input: string | number): Record<string, number>;
export function appendSet(active: Session | null, exercise: Exercise, input: {weightKg?: string | number; reps?: number; durationSeconds?: number}, now: string, id: string): Session;
export function remainingSeconds(end: number, now: number): number;
export function shouldStartRest(exercise: Exercise, completedCount: number): boolean;

/**
 * Deleting a wall: the scenarios of specs/walls/select-wall.feature that run at unit level.
 * Tests use the public API of core only (docs/api/walls.md).
 */
import { describe, expect, it } from 'vitest';
import {
  addWall,
  CommandError,
  type CommandErrorCode,
  createProject,
  deleteWall,
  type Level,
  lengthsEqual,
  type Mm,
  mm,
  type Point,
  type Project,
  undo,
  type Wall,
  type WallId,
  wallsOf,
} from './index';

/** A point of the plan, in millimeters. */
function at(x: number, y: number): Point {
  return { x: mm(x), y: mm(y) };
}

/** The level of the project named "Level 0" (read again each time: the accessors are live). */
function levelZero(project: Project): Level {
  const level = project.levels.find((candidate) => candidate.name === 'Level 0');
  if (!level) throw new Error('The project has no level named "Level 0"');
  return level;
}

/** The only wall of "Level 0". Throws when there is not exactly one. */
function soleWall(project: Project): Wall {
  const [wall, ...others] = wallsOf(levelZero(project));
  if (!wall || others.length > 0) throw new Error('Expected exactly one wall on "Level 0"');
  return wall;
}

function expectLength(actual: Mm, expected: Mm): void {
  expect(lengthsEqual(actual, expected), `${actual} mm is not ${expected} mm`).toBe(true);
}

function expectPoint(actual: Point, expected: Point): void {
  expectLength(actual.x, expected.x);
  expectLength(actual.y, expected.y);
}

/** Asserts that deleting the wall is refused with a {@link CommandError} of the given code. */
function expectDeletionRefused(project: Project, wallId: WallId, code: CommandErrorCode): void {
  let error: unknown;
  try {
    deleteWall(project, wallId);
  } catch (caught) {
    error = caught;
  }
  expect(error).toBeInstanceOf(CommandError);
  expect(error).toHaveProperty('code', code);
}

describe('deleteWall', () => {
  it('@WALL-111 deletes the wall, and undo brings it back with the same id, start, end, thickness and height', () => {
    const project = createProject();
    const wallId = addWall(project, levelZero(project).id, {
      start: at(0, 0),
      end: at(3500, 0),
    });
    const before = soleWall(project);

    deleteWall(project, wallId);

    expect(levelZero(project).elements).toHaveLength(0);
    expect(project.canUndo).toBe(true);

    undo(project);

    const restored = soleWall(project);
    expect(restored.id).toBe(wallId);
    expectPoint(restored.start, before.start);
    expectPoint(restored.end, before.end);
    expectLength(restored.thickness, before.thickness);
    expectLength(restored.height, before.height);
    expect(project.canUndo).toBe(true);

    // The next undo reverts the step before the deletion: the creation of the wall.
    undo(project);

    expect(levelZero(project).elements).toHaveLength(0);
  });

  it('@WALL-112 refuses to delete a wall the project does not have, and leaves nothing to undo', () => {
    const project = createProject();

    // An id the project never had (docs/api/walls.md).
    expectDeletionRefused(project, 'no-such-wall' as WallId, 'unknown-wall');

    expect(project.canUndo).toBe(false);
    expect(project.hasUnsavedChanges).toBe(false);
  });
});

// @vitest-environment jsdom
import { addWall, createProject, type Level, mm, type Point, wallsOf } from '@cabane3d/core';
import { describe, expect, it } from 'vitest';
import { wallAt } from './hit-test';
import { showPlanElements } from './plan-elements';

function at(x: number, y: number): Point {
  return { x: mm(x), y: mm(y) };
}

/** The level of a new project with walls through the given pairs of points (200 mm thick). */
function levelWith(...walls: readonly (readonly [Point, Point])[]): Level {
  const project = createProject();
  for (const [start, end] of walls) {
    const first = project.levels[0];
    if (first) addWall(project, first.id, { start, end });
  }
  const level = project.levels[0];
  if (!level) throw new Error('a new project has a level');
  return level;
}

describe('wallAt', () => {
  // From (0, 0) to (3500, 0): the thickness is on the right, below the axis (Y up).
  const level = levelWith([at(0, 0), at(3500, 0)]);
  const walls = wallsOf(level);
  const id = walls[0]?.id;

  it('finds the wall whose footprint contains the point, edges included', () => {
    expect(wallAt(walls, at(1750, -100))).toBe(id);
    expect(wallAt(walls, at(0, 0))).toBe(id);
    expect(wallAt(walls, at(3500, -200))).toBe(id);
  });

  it('finds nothing outside the footprint', () => {
    expect(wallAt(walls, at(1750, 50))).toBeNull();
    expect(wallAt(walls, at(1750, -250))).toBeNull();
    expect(wallAt(walls, at(-10, -100))).toBeNull();
    expect(wallAt(walls, at(3510, -100))).toBeNull();
    expect(wallAt([], at(0, 0))).toBeNull();
  });

  it('follows the direction of the wall', () => {
    // Up the Y axis: the right of (0, 1) is (1, 0).
    const up = wallsOf(levelWith([at(0, 0), at(0, 3000)]));
    expect(wallAt(up, at(100, 1500))).toBe(up[0]?.id);
    expect(wallAt(up, at(-100, 1500))).toBeNull();
  });

  it('prefers the last created wall where walls overlap', () => {
    const both = wallsOf(levelWith([at(0, 0), at(3500, 0)], [at(1000, 0), at(2000, 0)]));
    expect(wallAt(both, at(1500, -100))).toBe(both[1]?.id);
    expect(wallAt(both, at(500, -100))).toBe(both[0]?.id);
  });
});

describe('showPlanElements, selection', () => {
  it('marks the selected wall and lists a handle at each of its ends', () => {
    const walls = wallsOf(levelWith([at(0, 0), at(3500, 0)], [at(0, 1000), at(0, 3000)]));
    const list = document.createElement('ul');

    showPlanElements(list, walls, [], [], null, walls[1]?.id ?? null);

    const selected = [...list.querySelectorAll<HTMLElement>('[data-element="wall"]')].map(
      (item) => item.dataset.selected,
    );
    expect(selected).toEqual(['false', 'true']);
    const handles = [...list.querySelectorAll<HTMLElement>('[data-element="handle"]')].map(
      (item) => [Number(item.dataset.x), Number(item.dataset.y)],
    );
    expect(handles).toEqual([
      [0, 1000],
      [0, 3000],
    ]);
  });

  it('lists no handle when nothing is selected', () => {
    const walls = wallsOf(levelWith([at(0, 0), at(3500, 0)]));
    const list = document.createElement('ul');

    showPlanElements(list, walls, [], [], null, null);

    expect(list.querySelector('[data-selected="true"]')).toBeNull();
    expect(list.querySelector('[data-element="handle"]')).toBeNull();
  });
});

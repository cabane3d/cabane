/**
 * Finding the wall under a plan point, for the Select tool (specs/walls/select-wall.feature).
 * Pure: the plan canvas calls it with the plan point under a click.
 */
import type { Point, Wall, WallId } from '@cabane3d/core';

/**
 * Whether `point` lies inside the footprint of `wall`: between its start and its end along its
 * axis, and between its axis and its thickness, to the right of the direction `start → end`
 * (`Wall.corners`). The edges are inside.
 */
function isInside(wall: Wall, point: Point): boolean {
  const dx = wall.end.x - wall.start.x;
  const dy = wall.end.y - wall.start.y;
  const length = wall.length;
  if (!(length > 0)) return false;
  const relative = { x: point.x - wall.start.x, y: point.y - wall.start.y };
  // Along the axis, and to the right of it: right of (dx, dy) is (dy, -dx) / length.
  const along = (relative.x * dx + relative.y * dy) / length;
  const right = (relative.x * dy - relative.y * dx) / length;
  return along >= 0 && along <= length && right >= 0 && right <= wall.thickness;
}

/**
 * The id of the wall whose footprint contains `point`, or `null`. Where walls overlap, the one
 * drawn last (the last created) wins: it is the one seen on top.
 */
export function wallAt(walls: readonly Wall[], point: Point): WallId | null {
  for (let index = walls.length - 1; index >= 0; index -= 1) {
    const wall = walls[index];
    if (wall && isInside(wall, point)) return wall.id;
  }
  return null;
}

import type { Wall } from '@cabane3d/core';
import { Trash2 } from 'lucide-react';
import { useId } from 'react';
import { IconButton } from '../components/icon-button';
import { ScrollArea } from '../components/scroll-area';
import { Separator } from '../components/separator';

export interface PropertiesPanelProps {
  /** The selected wall, or `undefined` when nothing is selected. */
  readonly wall: Wall | undefined;
  /** The user chose the Delete wall button: delete the selected wall. */
  readonly onDeleteWall: () => void;
}

/**
 * The Properties panel, docked on the right of the Main window (specs/walls/select-wall.feature,
 * docs/design/main-window.md): "Nothing selected", or the selected wall with its trash button.
 * Its fields come with edit-wall.feature.
 */
export function PropertiesPanel({ wall, onDeleteWall }: PropertiesPanelProps) {
  const headingId = useId();
  return (
    <aside
      aria-label="Properties"
      className="flex w-panel shrink-0 flex-col border-l bg-background"
    >
      {/* The header shared by the docked panels: a muted title on a bar-high strip. */}
      <div className="flex min-h-bar shrink-0 items-center px-3">
        <h2 className="truncate font-semibold text-muted-foreground">Properties</h2>
      </div>
      <Separator />
      <ScrollArea className="min-h-0 flex-1">
        <div className="flex flex-col gap-4 p-3">
          {wall ? (
            <section aria-labelledby={headingId} className="flex flex-col gap-2">
              <div className="flex items-center justify-between gap-2">
                <h3 id={headingId} className="font-semibold text-lg">
                  Wall
                </h3>
                {/* No confirmation: the deletion is one undo step. */}
                <IconButton
                  label="Delete wall"
                  shortcut="Delete"
                  icon={<Trash2 />}
                  tooltipSide="left"
                  onClick={onDeleteWall}
                />
              </div>
            </section>
          ) : (
            <p className="text-muted-foreground">Nothing selected</p>
          )}
        </div>
      </ScrollArea>
    </aside>
  );
}

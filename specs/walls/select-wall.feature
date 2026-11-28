@wip
Feature: Select a wall

  A wall is selected with the Select tool by clicking inside its footprint;
  clicking on an empty part of the plan clears the selection. One wall is
  selected at a time. A selected wall is drawn in the selection color with a
  handle at each end (docs/design/plan-drawing.md).

  This feature builds on draw-wall.feature (the walls, the Wall tool, Undo and
  Redo), tool-bar.feature (the Select tool, which finally does something) and
  plan-view.feature. It also creates the Properties panel, on the right of the
  Main window. With no wall selected, the Properties panel shows "Nothing
  selected". With a wall selected, it shows the heading "Wall"; its fields
  (Length, Thickness, Height) come with edit-wall.feature.

  The selection is not part of the project: it is not saved and cannot be
  undone. It is cleared when the selected wall is deleted, when the Wall tool
  is chosen, and when the change that created the wall is undone.

  Deleting a wall removes it from the project and can be undone. A selected wall
  is deleted with the trash button of the Properties panel, named "Delete wall",
  or with the Delete key of the keyboard. Neither asks for confirmation: the
  deletion is one undo step. The Delete key is ignored while the focus is in a
  text field (it edits the text then) and when no wall is selected.

  Test contract: docs/api/walls.md gives the core API, the results of each
  command (including refusals) and what the interface exposes for each step.
  Tests use nothing else.

  Out of scope: the fields of the Properties panel and every edit of a wall
  (edit-wall.feature), selecting several walls, moving a wall or its ends with
  the mouse, copy and paste, the other kinds of element.

  Rule: A wall can be deleted

    @WALL-111 @unit
    Scenario: Deleting a wall
      Given a new project
      And a wall added from (0 mm, 0 mm) to (3500 mm, 0 mm) on "Level 0"
      When the wall is deleted
      Then "Level 0" contains no element
      When the last change is undone
      Then "Level 0" contains 1 wall with the same start, end, thickness and height

    @WALL-112 @unit
    Scenario: A wall that does not exist cannot be deleted
      Given a new project
      When a wall that does not exist is deleted
      Then the deletion is refused because the wall does not exist
      And there is nothing to undo

  Rule: A selected wall is deleted from the Properties panel or with the Delete key

    @WALL-126 @e2e @electron
    Scenario: The trash button deletes the selected wall
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the wall is selected
      When the user chooses the Delete wall button of the Properties panel
      Then the project has no wall
      And nothing is selected
      And the Properties panel shows "Nothing selected"

    @WALL-127 @e2e @electron
    Scenario: The Delete key deletes the selected wall
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the wall is selected
      When the user presses Delete
      Then the project has no wall
      And nothing is selected

    @WALL-128 @e2e @electron
    Scenario: The Delete key does nothing when no wall is selected
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the Select tool is active
      When the user presses Delete
      Then the project has 1 wall on "Level 0"

    @WALL-129 @e2e @electron
    Scenario: Undo brings a deleted wall back
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the wall is selected
      And the user pressed Delete
      When the user chooses the Undo button of the Top bar
      Then the project has 1 wall on "Level 0"
      And nothing is selected

  Rule: A wall is selected with the Select tool

    @WALL-113 @e2e @electron
    Scenario: With nothing selected, the Properties panel says so
      Given a new project is open in the Main window
      Then the Properties panel is displayed
      And it shows "Nothing selected"

    @WALL-114 @e2e @electron
    Scenario: Clicking a wall selects it
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the Select tool is active
      When the user clicks the plan inside the wall
      Then the wall is selected
      And the Properties panel shows "Wall"
      And the plan shows a handle at each end of the wall

    @WALL-115 @e2e @electron
    Scenario: Clicking an empty part of the plan clears the selection
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the wall is selected
      When the user clicks the plan on an empty part
      Then nothing is selected
      And the Properties panel shows "Nothing selected"

    @WALL-116 @e2e @electron
    Scenario: Only one wall is selected at a time
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And a wall is drawn from (1000 mm, -2000 mm) to (4500 mm, -2000 mm)
      And the first wall is selected
      When the user clicks the plan inside the second wall
      Then only the second wall is selected

    @WALL-117 @e2e @electron
    Scenario: Choosing the Wall tool clears the selection
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the wall is selected
      When the user chooses the Wall tool
      Then nothing is selected

    @WALL-123 @e2e @electron
    Scenario: Undoing the creation of the selected wall clears the selection
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the wall is selected
      When the user chooses the Undo button of the Top bar
      Then the project has no wall
      And nothing is selected

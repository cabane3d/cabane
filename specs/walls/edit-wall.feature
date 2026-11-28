@wip
Feature: Edit a wall

  A selected wall is edited in the Properties panel, on the right of the Main
  window, with the fields Length, Thickness and Height, in the display unit.

  This feature builds on select-wall.feature (the selection, the Properties
  panel and the deletion of a wall), draw-wall.feature (the walls, Undo and
  Redo) and length-field.feature. It adds the three fields to the Properties
  panel and the commands that change a wall.

  Thickness and height only have to be greater than zero. The length is the
  distance between the start and end points. Changing the length moves the end
  point along the current direction of the wall: the start point and the
  direction do not change, and the thickness stays on the same side. Other walls
  are never moved, even those that share the end point of the edited wall; a
  joint between walls (draw-wall.feature) is derived from the walls, so it
  follows the edited wall.

  The three fields are Length fields (length-field.feature): units,
  calculations, refusal of zero or negative values, and the question asked when
  a field is emptied. In the Properties panel a field cannot be empty: an empty
  entry is refused like any entry that is not a length, and the wall is not
  deleted. A wall is deleted with the trash button or the Delete key
  (select-wall.feature).

  Test contract: docs/api/walls.md gives the core API, the results of each
  command (including refusals) and what the interface exposes for each step.
  Tests use nothing else.

  Out of scope: selecting several walls, moving a wall or its ends with the
  mouse, changing the start point, copy and paste, the default
  thickness and height of the project, the other kinds of element.

  Rule: Thickness and height can be changed after the wall is created

    @WALL-101 @unit
    Scenario: Changing the thickness of a wall
      Given a new project
      And a wall added from (0 mm, 0 mm) to (3500 mm, 0 mm) on "Level 0"
      When the thickness of the wall is set to 300 mm
      Then the wall has a thickness of 300 mm
      And the wall has a height of 2500 mm
      And the wall starts at (0 mm, 0 mm) and ends at (3500 mm, 0 mm)

    @WALL-102 @unit
    Scenario: Changing the height of a wall
      Given a new project
      And a wall added from (0 mm, 0 mm) to (3500 mm, 0 mm) on "Level 0"
      When the height of the wall is set to 3000 mm
      Then the wall has a height of 3000 mm
      And the wall has a thickness of 200 mm

    @WALL-103 @unit
    Scenario Outline: A thickness or a height that is not positive is refused
      Given a new project
      And a wall added from (0 mm, 0 mm) to (3500 mm, 0 mm) on "Level 0"
      When the <property> of the wall is set to <value>
      Then the change is refused because the <property> must be positive
      And the wall has a <property> of <unchanged>
      And there is nothing to redo

      Examples:
        | property  | value | unchanged |
        | thickness | 0 mm  | 200 mm    |
        | thickness | -5 mm | 200 mm    |
        | height    | 0 mm  | 2500 mm   |
        | height    | -5 mm | 2500 mm   |

    @WALL-104 @unit
    Scenario: Changing the project defaults does not change existing walls
      Given a new project
      And a wall added from (0 mm, 0 mm) to (3500 mm, 0 mm) on "Level 0"
      When the default wall thickness of the project is set to 100 mm
      Then the wall has a thickness of 200 mm

    @WALL-105 @unit
    Scenario: A wall that does not exist cannot be changed
      Given a new project
      When the thickness of a wall that does not exist is set to 300 mm
      Then the change is refused because the wall does not exist
      And there is nothing to undo

    @WALL-106 @unit
    Scenario: Changing a wall can be undone and redone
      Given a new project
      And a wall added from (0 mm, 0 mm) to (3500 mm, 0 mm) on "Level 0"
      And the thickness of the wall is set to 300 mm
      When the last change is undone
      Then the wall has a thickness of 200 mm
      When the last change is redone
      Then the wall has a thickness of 300 mm

  Rule: The length moves the end point along the wall direction

    @WALL-107 @unit
    Scenario Outline: Changing the length of a wall
      Given a new project
      And a wall added from <start> to <end> on "Level 0"
      When the length of the wall is set to 2000 mm
      Then the wall starts at <start> and ends at <new end>
      And the wall has a thickness of 200 mm

      Examples:
        | start        | end                | new end            |
        | (0 mm, 0 mm) | (3500 mm, 0 mm)    | (2000 mm, 0 mm)    |
        | (0 mm, 0 mm) | (0 mm, -3500 mm)   | (0 mm, -2000 mm)   |
        | (0 mm, 0 mm) | (3000 mm, 4000 mm) | (1200 mm, 1600 mm) |

    @WALL-108 @unit
    Scenario: A length that is not positive is refused
      Given a new project
      And a wall added from (0 mm, 0 mm) to (3500 mm, 0 mm) on "Level 0"
      When the length of the wall is set to 0 mm
      Then the change is refused because the length must be positive
      And the wall ends at (3500 mm, 0 mm)

    @WALL-109 @unit
    Scenario: Walls sharing the end point are not moved
      Given a new project
      And a wall added from (0 mm, 0 mm) to (3500 mm, 0 mm) on "Level 0"
      And a wall added from (3500 mm, 0 mm) to (3500 mm, -2000 mm) on "Level 0"
      When the length of the first wall is set to 3000 mm
      Then the first wall ends at (3000 mm, 0 mm)
      And the second wall starts at (3500 mm, 0 mm)

    @WALL-110 @unit
    Scenario: A length change keeps a precise direction
      Given a new project
      And a wall added from (0 mm, 0 mm) to (1000 mm, 1000 mm) on "Level 0"
      When the length of the wall is set to 3000 mm
      Then the wall has a length of 3000 mm within the core tolerance
      And the direction of the wall is still 45 degrees within the core tolerance

  Rule: A wall is edited in the Properties panel

    @WALL-125 @e2e @electron
    Scenario: The fields show the values of the selected wall
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      When the user clicks the plan inside the wall
      Then the Properties panel shows "Wall" with a Length of 3500 mm, a Thickness of 200 mm and a Height of 2500 mm

    @WALL-118 @e2e @electron
    Scenario: A shortcut typed in a field does not change the tool
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the wall is selected
      When the user types "w" in the Thickness field of the Properties panel
      Then the Select tool is active

    @WALL-119 @e2e @electron
    Scenario: Editing the thickness and the height
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the wall is selected
      When the user sets the Thickness to "30 cm" in the Properties panel
      And the user sets the Height to "3 m" in the Properties panel
      Then the Properties panel shows a Thickness of 300 mm and a Height of 3000 mm
      And the plan shows the wall 300 mm thick

    @WALL-120 @e2e @electron
    Scenario: Editing the length
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the wall is selected
      When the user sets the Length to "2 m" in the Properties panel
      Then the wall ends at (3000 mm, 1000 mm)

    @WALL-121 @e2e @electron
    Scenario: A change in the Properties panel can be undone
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the wall is selected
      And the user set the Thickness to "30 cm" in the Properties panel
      When the user chooses the Undo button of the Top bar
      Then the Properties panel shows a Thickness of 200 mm

    @WALL-130 @e2e @electron
    Scenario: A field cannot be emptied
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the wall is selected
      When the user empties the Thickness field in the Properties panel
      Then the Thickness field is marked invalid with a message
      And the plan shows the wall 200 mm thick
      And the project has 1 wall on "Level 0"

    @WALL-131 @e2e @electron
    Scenario: The Delete key edits the text of a field instead of deleting the wall
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      And the wall is selected
      When the user presses Delete in the Thickness field of the Properties panel
      Then the project has 1 wall on "Level 0"

    @WALL-124 @visual
    Scenario: A selected wall
      Given a new project is open in the Main window
      And a wall is drawn from (1000 mm, 1000 mm) to (4500 mm, 1000 mm)
      When the user clicks the plan inside the wall
      Then the plan and the Properties panel match their reference screenshot

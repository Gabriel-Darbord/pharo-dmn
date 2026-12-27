# Faults in a table

A table can be wrong although every cell is right. This library finds two faults before the table runs:

- a **gap**: a case that no rule covers;
- an **overlap**: two rules that hold for the same case, where the hit policy forbids it.

```smalltalk
table := DMNDecisionTable new
	input: 'Age' type: 'number';
	input: 'Member' type: 'boolean';
	output: 'Price' type: 'number';
	rule: #( '<= 18' '-' ) gives: #( '5' );
	rule: #( '[18..65)' 'true' ) gives: #( '8' );
	rule: #( '> 65' '-' ) gives: #( '7' );
	yourself.
(String lf join: (table faults collect: [ :each | each text ]))
```

```text
rules 1 and 2 overlap: Age 18, Member true
no rule covers: Age (18..65), Member false
no rule covers: Age 65
```

`model faults` does this for all tables of a model. In the inspector, a table and a model have a pane `Faults`.

## What it looks for

| Hit policy | Gaps | Overlaps |
| --- | --- | --- |
| `UNIQUE` | yes | yes |
| `ANY` | yes | only of rules with different results |
| the others | yes | no, because several rules may hold |

A table with a default value has no gaps: the default covers them.

The constants in the cells cut the values of each input into pieces, such as "below 18", "18", "between 18 and 65". All values of a piece get the same answers. So the library looks at pieces, and not at all numbers.

A `null` is a case only when a cell speaks about it. A table that never mentions `null` is not told that it forgot it.

## What it cannot decide

A cell can use more than its input and constants, such as `> Limit`. Then nobody knows before the run whether it holds. This gives no fault but a **doubt**:

```smalltalk
table := DMNDecisionTable new
	input: 'Age' type: 'number';
	output: 'Price' type: 'number';
	rule: #( '< Limit' ) gives: #( '5' );
	rule: #( '>= 18' ) gives: #( '10' );
	yourself.
table analysis faults isEmpty. "true"
table analysis doubts first text. "'rules 1 and 2 may overlap. It depends on the cell `< Limit` of rule 1, Age'"
```

`faults` holds only what is sure. `analysis doubts` holds the rest: read them, they may be right. Doubts come from:

- cells and default values that need a value of the run;
- inputs that are computed, or two columns that read the same input;
- allowed values that cannot be listed as constants;
- a table that is so large that the search stops;
- a column of times, or of dates with times, whose cells do not share one time zone. Such values have no common order.

The values of such a column are read as if they had the same kind of time zone as the cells. Times, and dates with times, are compared in whole seconds, as in the official tests, so nothing lies between `23:59:58` and `23:59:59`. Durations are compared as they are: `PT0.5S` lies between `PT0S` and `PT1S`.

## How it was checked

The tests make 1,000 random tables and try every combination of a small set of values on them. What they find is compared with `faults`: nothing may be missing, and nothing may be too much.

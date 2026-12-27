# Why this answer?

A run keeps what it did. Ask it why a decision has its value, or open it in the inspector.

## In code

```smalltalk
model := DMNModel fromFile: 'ticket.dmn' asFileReference.
run := model runWith: { 'Age' -> 30. 'Member' -> false }.
run valueOf: 'Price'. "10"

result := (run tablesOf: 'Price') first.
result matchedNumbers asArray. "#(3)"
result inputs asArray. "an Array(30 false)"
result explanation
```

```text
the table gives 10
	Age is 30
	Member is false
	rule 1: < 18 -> no, - -> yes
	rule 2: [18..65) -> yes, true -> no
	rule 3 matches, and is taken: [18..65) -> yes, false -> yes
	rule 4: >= 65 -> no, - -> yes
```

- `run resultOf: 'Price'` is about a decision. Its `explanation` holds the tables, the problems, and the decisions below it.
- `run tablesOf: 'Price'` has one `DMNTableResult` for each time that a table of the decision ran.
- `rules` of a table result has each rule, with the answer of each cell: `true`, `false`, or `nil` when the cell has no answer.
- `matches` are the rules that hold, and `selected` are those that the hit policy took.

A decision runs when somebody asks for its value. A decision that nobody needed has no value, and its explanation says so.

## Null has a reason

In FEEL, an error does not stop the run. The part that went wrong gives `null`, and the rest goes on. The run keeps the reason:

```smalltalk
run := model runWith: { 'Age' -> nil. 'Member' -> false }.
run valueOf: 'Price'. "nil"
run problems first text. "'No rule matches'"
```

`printString` of a problem says also where it is. For one expression, see [FEEL](feel.md#null-has-a-reason).

## In the inspector

Inspect a run to see the graph of the model with the values. A click on a node opens its result.

![The graph of the ticket model, with 7 under Price](images/run-graph.png)

Inspect the result of a table to see each cell. Green cells hold and red cells do not. The rule that gave the value is all green.

![The rules of the ticket table. Rule 4 is taken.](images/run-rules.png)

Other panes list the values, the tables and the problems of a run. A model shows its graph, its problems and its faults, also before it runs.

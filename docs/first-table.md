# A first table, drawn in an editor

This page draws a decision table in an editor, runs it in Pharo, and asks why it gave its answer.

The table says what a ticket costs. The result is in [examples/ticket.dmn](examples/ticket.dmn), so you can also start with the second step.

## 1. Draw it

DMN is a standard, so many editors can write a file for it. [demo.bpmn.io/dmn](https://demo.bpmn.io/dmn) runs in a browser and needs no account. [Camunda Modeler](https://camunda.com/download/modeler/) is a program with the same editor.

First draw the graph. It has one decision, `Price`, and the two input data that it needs, `Age` and `Member`. Draw an arrow from each input data to the decision.

![The decision Price, with arrows from the input data Age and Member](images/editor-graph.png)

The arrows count. A decision knows only the names that an arrow brings to it. Without the arrow from `Age`, the name `Age` means nothing in the table.

Then open the decision and fill in the table.

![The table: below 18 the price is 5, from 18 to 65 it is 8 for members and 10 for others, and from 65 on it is 7](images/editor-table.png)

- Each row is a **rule**. It holds when all its cells on the left hold. Then its cell on the right gives the price.
- `[18..65)` is a **range**. The square bracket takes 18 with it. The round bracket leaves 65 out.
- An empty cell on the left, or `-`, takes every value.
- **Unique** is the **hit policy**. It says that at most one rule may hold for any input. [Tables in Pharo](in-pharo.md#hit-policies) lists the others.

Save the file as `ticket.dmn`, in the folder of your image.

## 2. Run it

```smalltalk
model := DMNModel fromFile: 'ticket.dmn' asFileReference.
model evaluate: 'Price' with: { 'Age' -> 30. 'Member' -> true }. "8"
model evaluate: 'Price' with: { 'Age' -> 12. 'Member' -> false }. "5"
```

`DMNModel class>>fromFile:` checks the file. A model that is wrong signals a `DMNError`, which names the wrong element.

## 3. Look for faults

The library can look at the table before it runs, and find cases that no rule covers and rules that overlap:

```smalltalk
model faults isEmpty. "true"
```

[Faults in a table](faults.md) shows what it finds.

## 4. Ask why

`evaluate:with:` gives only the value. A run keeps how it was found:

```smalltalk
run := model runWith: { 'Age' -> 70. 'Member' -> false }.
run valueOf: 'Price'. "7"
(run resultOf: 'Price') explanation
```

```text
Price is 7
	the table gives 7
		Age is 70
		Member is false
		rule 1: < 18 -> no, - -> yes
		rule 2: [18..65) -> no, true -> no
		rule 3: [18..65) -> no, false -> yes
		rule 4 matches, and is taken: >= 65 -> yes, - -> yes
	Age is 70
	Member is false
```

[Why this answer?](why.md) says more, and shows the inspector.

## Next

- [Test the table with SUnit](tests.md)
- [Write a table in Pharo](in-pharo.md)
- [Write expressions in FEEL](feel.md)

# Tables and models in Pharo

A model does not need a file. This page writes a table in Pharo, and then a model with several decisions.

## A table

```smalltalk
table := DMNDecisionTable new
	hitPolicy: 'UNIQUE';
	input: 'Age' type: 'number';
	input: 'Member' type: 'boolean';
	output: 'Price' type: 'number';
	rule: #( '< 18' '-' ) gives: #( '5' );
	rule: #( '[18..65)' 'true' ) gives: #( '8' );
	rule: #( '[18..65)' 'false' ) gives: #( '10' );
	rule: #( '>= 65' '-' ) gives: #( '7' );
	yourself.

result := table runWith: { 'Age' -> 40. 'Member' -> true }.
result value. "8"
result matchedNumbers asArray. "#(2)"
```

Every cell is a text in [FEEL](feel.md). A string in a cell has its own quotes, as in `'"gold"'`. A cell on the left is a test, and a cell on the right is an expression, which may use the inputs.

A table with one output gives its value. A table with several outputs gives a context, which is an `OrderedDictionary` in Pharo:

```smalltalk
several := DMNDecisionTable new
	input: 'Weight' type: 'number';
	output: 'Carrier' type: 'string';
	output: 'Cost' type: 'number';
	rule: #( '<= 2' ) gives: #( '"letter"' '3' );
	rule: #( '> 2' ) gives: #( '"parcel"' '3 + Weight * 0.5' );
	yourself.
((several runWith: { 'Weight' -> 10 }) value at: 'Cost') printString. "'8.0'"
```

An input can be an expression, such as `input: 'Price * Count'`. Give the names of the expression to `runWith:`.

An output may have a value for the case that no rule holds, and a column may say which values it allows:

```smalltalk
stars := DMNDecisionTable new
	input: 'Color' type: 'string';
	output: 'Stars' type: 'number';
	rule: #( '"red"' ) gives: #( '3' );
	yourself.
stars outputs first default: '1'.
stars inputs first values: '"red", "green", "blue"'.
(stars runWith: { 'Color' -> 'green' }) value. "1"
(stars runWith: { 'Color' -> 'pink' }) inputs first. "nil"
```

The table reads a value that an input does not allow as `null`, and a result that an output does not allow becomes `null`. In a model, the run says so in its problems.

## Hit policies

The hit policy says what happens when several rules hold. Write its name or its letter.

| Policy | Letter | Result |
| --- | --- | --- |
| `UNIQUE` | `U` | At most one rule may hold. Two rules give `nil`, with a problem. This is the policy of a table that names none. |
| `ANY` | `A` | Several rules may hold when they give the same result. |
| `PRIORITY` | `P` | The result that comes first in the values of the output. |
| `FIRST` | `F` | The result of the first rule that holds. |
| `RULE ORDER` | `R` | The list of all results, in the order of the rules. |
| `OUTPUT ORDER` | `O` | The list of all results, in the order of the values of the output. |
| `COLLECT` | `C` | The list of all results. `C+`, `C<`, `C>` and `C#` give their sum, minimum, maximum and number. |

When no rule holds, and the table has no default, the result is `nil` with a problem. This is so for every policy. Some other engines give an empty list for `COLLECT`.

## A model

A model has input data and decisions. A decision says what it requires. As in a drawn model, it knows no other names.

```smalltalk
shop := DMNModel named: 'Shop'.
shop addInput: 'Age' type: 'number'.
shop addInput: 'Seats' type: 'number'.
(shop addDecision: 'Ticket' type: 'string')
	requires: 'Age';
	expression: 'if Age < 18 then "reduced" else "full"'.
(shop addDecision: 'Total Price' type: 'number')
	requires: 'Ticket';
	requires: 'Seats';
	expression: 'Seats * (if Ticket = "reduced" then 5 else 10)'.

shop evaluate: 'Total Price' with: { 'Age' -> 12. 'Seats' -> 3 }. "15"
```

A decision table can be the expression of a decision too:

```smalltalk
(shop addDecision: 'Snack' type: 'string')
	requires: 'Ticket';
	expression: (DMNDecisionTable new
		input: 'Ticket' type: 'string';
		output: 'Snack' type: 'string';
		rule: #( '"reduced"' ) gives: #( '"apple"' );
		rule: #( '"full"' ) gives: #( '"coffee"' );
		yourself).
shop evaluate: 'Snack' with: { 'Age' -> 40 }. "'coffee'"
```

## Values

| In Pharo | In FEEL |
| --- | --- |
| `nil` | `null` |
| `true`, `false` | boolean |
| any finite number | number, with 34 digits. A `Float` is taken as it is printed: `0.1` is 0.1. |
| `String`, `Symbol` | string |
| `Date`, `Time`, `DateAndTime` | date, time, date and time |
| `Duration` | days and time duration |
| a collection | list |
| a `Dictionary` | context |

A result comes back as a value of FEEL. Its numbers are `Decimal` numbers of [pharo-decimal](https://github.com/Gabriel-Darbord/pharo-decimal), which calculate with the other numbers of Pharo. Its dates and times are objects of this library. `asDate`, `asTime`, `asDateAndTime` and `asDuration` answer those of Pharo:

```smalltalk
(FEEL evaluate: '0.1 + 0.2') = (3/10). "true"
(FEEL evaluate: 'date("2026-12-25") + duration("P1D")') asDate dayOfMonth. "26"
```

Any other object signals a `FEELException`. To give one to a model, make a `Dictionary` of what the model may see.
